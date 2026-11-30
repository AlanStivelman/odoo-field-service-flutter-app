import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/sync/models/outbox_op.dart';
import 'package:taqnix_fsm_app/features/sync/data/outbox_repository.dart';

import 'helpers/test_env.dart';

void main() {
  late TestEnv env;
  late DateTime now;

  setUp(() {
    now = DateTime.utc(2026, 10, 26, 9);
    env = TestEnv(clock: () => now);
  });
  tearDown(() => env.dispose());

  Future<OutboxOp> add(String type, {int orderId = 1, Map<String, dynamic>? payload, String? uuid}) =>
      env.outbox.enqueue(type: type, orderId: orderId, payload: payload ?? {}, uuid: uuid);

  test('operations come out in the order they were created', () async {
    await add(OpType.notesSet);
    await add(OpType.checklistSet);
    await add(OpType.materialSet);
    final batch = await env.outbox.nextBatch();
    expect(batch.map((o) => o.type), [OpType.notesSet, OpType.checklistSet, OpType.materialSet]);
    expect(batch.map((o) => o.seq).toList(), [...batch.map((o) => o.seq)]..sort());
  });

  test('a batch holds at most the limit', () async {
    for (var i = 0; i < 120; i++) {
      await add(OpType.notesSet, payload: {'i': i});
    }
    final first = await env.outbox.nextBatch(limit: 50);
    expect(first.length, 50);
    expect(first.first.payload['i'], 0);
    expect(first.last.payload['i'], 49);
  });

  test('the batch stops after order_create (later ops need the real order id)', () async {
    await add(OpType.notesSet);
    await add(OpType.orderCreate, orderId: -5);
    await add(OpType.transition, orderId: -5);
    final batch = await env.outbox.nextBatch();
    expect(batch.map((o) => o.type), [OpType.notesSet, OpType.orderCreate]);
  });

  test('the same uuid cannot be queued twice (idempotency key)', () async {
    await add(OpType.notesSet, uuid: 'same');
    expect(() => add(OpType.notesSet, uuid: 'same'), throwsA(anything));
    expect((await env.outbox.all()).length, 1);
  });

  test('retries keep the uuid and back off exponentially', () async {
    final op = await add(OpType.transition);
    final rnd = Random(1);
    await env.outbox.markSending([op.uuid]);
    await env.outbox.markRetryLater([op.uuid], error: 'boom', random: rnd);
    var row = (await env.outbox.byUuid(op.uuid))!;
    expect(row.status, OutboxStatus.pending);
    expect(row.attempts, 1);
    expect(row.nextAttemptAt!.isAfter(now), isTrue);
    expect(row.uuid, op.uuid);
    // not due yet: nothing to send
    expect(await env.outbox.nextBatch(), isEmpty);
    now = row.nextAttemptAt!.add(const Duration(seconds: 1));
    expect((await env.outbox.nextBatch()).single.uuid, op.uuid);

    final d1 = OutboxRepository.backoff(1, random: Random(7));
    final d3 = OutboxRepository.backoff(3, random: Random(7));
    final d20 = OutboxRepository.backoff(20, random: Random(7));
    expect(d3, greaterThan(d1));
    expect(d20.inMinutes, lessThanOrEqualTo(10));
    // jitter: 50..100 % of the nominal delay
    for (var i = 0; i < 20; i++) {
      final d = OutboxRepository.backoff(4);
      expect(d.inMilliseconds, inInclusiveRange(20000, 40000));
    }
  });

  test('an operation that is waiting for its retry blocks later ones (strict order)', () async {
    final first = await add(OpType.transition);
    await add(OpType.notesSet);
    await env.outbox.markRetryLater([first.uuid]);
    expect(await env.outbox.nextBatch(), isEmpty);
  });

  test('too many failures park the operation as rejected', () async {
    final op = await add(OpType.transition);
    for (var i = 0; i < 12; i++) {
      await env.outbox.markRetryLater([op.uuid], error: 'x');
    }
    final row = (await env.outbox.byUuid(op.uuid))!;
    expect(row.status, OutboxStatus.rejected);
    expect(row.lastCode, 'too_many_attempts');
  });

  test('rejected operations are not sent again until retried', () async {
    final op = await add(OpType.transition);
    await env.outbox.markRejected(op.uuid, code: 'invalid_transition', message: 'no');
    expect(await env.outbox.nextBatch(), isEmpty);
    expect(await env.outbox.inFlightCount(), 0);
    expect(await env.outbox.unresolvedCount(), 1);
    await env.outbox.retry(op.uuid);
    expect((await env.outbox.nextBatch()).length, 1);
  });

  test('operations interrupted while sending are recovered as pending', () async {
    final op = await add(OpType.notesSet);
    await env.outbox.markSending([op.uuid]);
    expect(await env.outbox.nextBatch(), isEmpty);
    await env.outbox.recoverInterrupted();
    expect((await env.outbox.nextBatch()).single.uuid, op.uuid);
  });

  test('remapOrderId rewrites waiting operations', () async {
    await add(OpType.transition, orderId: -9);
    await env.outbox.remapOrderId(-9, 42);
    expect((await env.outbox.all()).single.orderId, 42);
  });
}
