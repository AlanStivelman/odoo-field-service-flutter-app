import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/core/api/api_client.dart';
import 'package:taqnix_fsm_app/core/db/key_value_store.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';
import 'package:taqnix_fsm_app/features/orders/models/order_state.dart';
import 'package:taqnix_fsm_app/features/sync/data/sync_engine.dart';
import 'package:taqnix_fsm_app/features/sync/models/outbox_op.dart';

import 'helpers/fake_http.dart';
import 'helpers/test_env.dart';

List<Map<String, dynamic>> _opsOf(FakeRequest r) => (r.body['ops'] as List).cast<Map<String, dynamic>>();

Map<String, dynamic> _applied(String uuid, {int? orderId, Map<String, dynamic> data = const {}}) =>
    {'uuid': uuid, 'status': 'applied', 'order_id': orderId, 'code': null, 'message': null, 'data': data};

void main() {
  late TestEnv env;

  setUp(() => env = TestEnv());
  tearDown(() => env.dispose());

  /// Answers every /sync call by applying all received operations.
  void answerApplyAll({List<Map<String, dynamic>> orders = const []}) {
    env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(results: [for (final op in _opsOf(r)) _applied(op['uuid'] as String, orderId: op['order_id'] as int?)], orders: orders)));
  }

  group('pull', () {
    test('first sync stores orders, offers, catalog, van stock and the cursors', () async {
      env.http.on('POST', '/sync', (r) {
        expect(r.body['cursor'], isNull);
        expect(r.body['include_catalog'], isTrue);
        expect(r.body['device_id'], 'device-1');
        expect(r.body['location'], {'lat': 25.2, 'lng': 55.27});
        return FakeResponse.ok(TestEnv.fixture());
      });
      final report = await env.engine.run();
      expect(report.ok, isTrue);
      expect((await env.orders.mine()).length, greaterThanOrEqualTo(4));
      expect((await env.orders.watchOffers().first).length, 2);
      expect(await env.catalog.count(), 17);
      expect((await env.catalog.byBarcode('6291003000011'))!.vanQty, 10);
      expect(await env.kv.get(KvKeys.cursor), isNotNull);
      expect(await env.kv.get(KvKeys.catalogCursor), isNotNull);
      expect(env.engine.status.phase, SyncPhase.idle);
      expect(env.engine.status.lastSyncAt, isNotNull);
    });

    test('later syncs send the cursors and are incremental', () async {
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.fixture()));
      await env.engine.run();
      final cursor = await env.kv.get(KvKeys.cursor);
      final catalogCursor = await env.kv.get(KvKeys.catalogCursor);
      env.http.requests.clear();
      env.http.on('POST', '/sync', (r) {
        expect(r.body['cursor'], cursor);
        expect(r.body['catalog_cursor'], catalogCursor);
        expect(r.body['include_catalog'], isFalse, reason: 'catalog was just loaded');
        return FakeResponse.ok(TestEnv.syncAnswer(removed: [3]));
      });
      await env.engine.run();
      expect(await env.orders.getOrder(3), isNull, reason: 'removed_order_ids');
    });

    test('van stock is a snapshot', () async {
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.fixture()));
      await env.engine.run();
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(vanStock: [
            {'product_id': 4, 'qty': 7.0}
          ])));
      await env.engine.run(includeCatalog: true);
      expect((await env.catalog.byId(4))!.vanQty, 7);
      expect((await env.catalog.byId(5))!.vanQty, 0, reason: 'was in van before, not listed now');
      expect((await env.catalog.byId(1))!.vanQty, 0);
    });
  });

  group('offline -> online', () {
    test('operations made offline are flushed in order when the connection is back', () async {
      env.online = false;
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      await env.orders.transition(1, OrderState.enRoute);
      await env.orders.transition(1, OrderState.arrived);
      await env.orders.setNotes(1, technicianNotes: 'offline note');
      var report = await env.engine.run();
      expect(report.offline, isTrue);
      expect(env.http.requests, isEmpty);
      expect(await env.outbox.inFlightCount(), 3);
      expect(env.engine.status.phase, SyncPhase.offline);

      env.online = true;
      answerApplyAll(orders: [
        TestEnv.orderJson(1, state: 'arrived', extra: {
          'technician_notes': 'offline note',
          'events': [],
        })
      ]);
      report = await env.engine.run();
      expect(report.ok, isTrue);
      expect(report.applied, 3);
      final sent = _opsOf(env.http.where('POST', '/sync').first);
      expect(sent.map((o) => o['type']), ['transition', 'transition', 'notes_set']);
      expect((sent[0]['payload'] as Map)['to'], 'en_route');
      expect((sent[1]['payload'] as Map)['to'], 'arrived');
      expect(sent[0]['device_time'], '2026-10-26T09:00:00Z');
      expect(await env.outbox.inFlightCount(), 0);
      expect(await env.outbox.unresolvedCount(), 0);
      final o = (await env.orders.getOrder(1))!;
      expect(o.state, OrderState.arrived);
      expect(o.events.where((e) => e.local), isEmpty, reason: 'acknowledged events are replaced by the server copies');
    });

    test('a lost connection in the middle keeps everything pending (no attempt counted) and the same uuids are sent again', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      await env.orders.setNotes(1, technicianNotes: 'x');
      env.http.offline = true;
      final report = await env.engine.run();
      expect(report.offline, isTrue);
      final op = (await env.outbox.all()).single;
      expect(op.status, OutboxStatus.pending);
      expect(op.attempts, 0);
      env.http.offline = false;
      answerApplyAll();
      await env.engine.run();
      expect(_opsOf(env.http.where('POST', '/sync').single).single['uuid'], op.uuid);
      expect(await env.outbox.unresolvedCount(), 0);
    });
  });

  group('batches', () {
    test('at most 50 operations per request', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      for (var i = 0; i < 120; i++) {
        await env.orders.setNotes(1, technicianNotes: 'n$i');
      }
      answerApplyAll();
      final report = await env.engine.run();
      final sizes = env.http.where('POST', '/sync').map((r) => _opsOf(r).length).toList();
      expect(sizes, [50, 50, 20]);
      expect(sizes.every((s) => s <= 50), isTrue);
      expect(report.applied, 120);
      expect(await env.outbox.unresolvedCount(), 0);
    });

    test('a 400 on a big batch falls back to one operation per request and parks the bad one', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      await env.orders.setNotes(1, technicianNotes: 'good 1');
      await env.orders.setNotes(1, technicianNotes: 'BAD');
      await env.orders.setNotes(1, technicianNotes: 'good 2');
      env.http.on('POST', '/sync', (r) {
        final ops = _opsOf(r);
        if (ops.any((o) => (o['payload'] as Map)['technician_notes'] == 'BAD')) return FakeResponse.error(400, 'bad_request', 'cannot parse');
        return FakeResponse.ok(TestEnv.syncAnswer(results: [for (final op in ops) _applied(op['uuid'] as String)]));
      });
      await env.engine.run();
      final left = await env.outbox.all();
      expect(left.length, 1);
      expect(left.single.payload['technician_notes'], 'BAD');
      expect(left.single.status, OutboxStatus.rejected);
    });
  });

  group('results', () {
    test('duplicate counts as applied', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      await env.orders.setNotes(1, technicianNotes: 'x');
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(results: [
            {'uuid': _opsOf(r).single['uuid'], 'status': 'duplicate', 'data': {}}
          ])));
      await env.engine.run();
      expect(await env.outbox.unresolvedCount(), 0);
    });

    test('rejected transition: stays in the outbox as an issue, state reverts, server order is fetched', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      final op = await env.orders.transition(1, OrderState.enRoute);
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(results: [
            {'uuid': op.uuid, 'status': 'rejected', 'code': 'not_assigned', 'message': 'This job is not yours any more'}
          ])));
      env.http.on('GET', '/orders/1', (r) => FakeResponse.ok(TestEnv.orderJson(1, state: 'assigned')));
      final notices = <SyncNotice>[];
      final sub = env.engine.notices.listen(notices.add);
      final report = await env.engine.run();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(report.rejected, 1);
      final row = (await env.outbox.byUuid(op.uuid))!;
      expect(row.status, OutboxStatus.rejected);
      expect(row.lastCode, 'not_assigned');
      expect(row.lastError, contains('not yours'));
      final order = (await env.orders.getOrder(1))!;
      expect(order.state, OrderState.assigned);
      expect(order.events.where((e) => e.local), isEmpty);
      expect(env.http.where('GET', '/orders/1'), hasLength(1));
      expect(notices.single.kind, SyncNoticeKind.issue);
      // A rejected operation is not sent again by itself.
      env.http.requests.clear();
      await env.engine.run();
      expect(_opsOf(env.http.where('POST', '/sync').single), isEmpty);
    });

    test('conflict is parked like a rejection', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      final op = await env.orders.transition(1, OrderState.enRoute);
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(
            results: [
              {'uuid': op.uuid, 'status': 'conflict', 'code': 'invalid_transition', 'message': 'already in progress'}
            ],
            orders: [TestEnv.orderJson(1, state: 'in_progress')],
          )));
      await env.engine.run();
      expect((await env.outbox.byUuid(op.uuid))!.status, OutboxStatus.conflict);
      expect((await env.orders.getOrder(1))!.state, OrderState.inProgress, reason: 'server state wins');
    });

    test('retry and discard of an issue', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      final op = await env.orders.transition(1, OrderState.enRoute);
      await env.outbox.markRejected(op.uuid, code: 'invalid_transition');
      await env.orders.recomputeState(1);
      env.http.on('GET', '/orders/1', (r) => FakeResponse.ok(TestEnv.orderJson(1, state: 'assigned')));
      await env.engine.retry((await env.outbox.byUuid(op.uuid))!);
      expect((await env.outbox.byUuid(op.uuid))!.status, OutboxStatus.pending);
      expect((await env.orders.getOrder(1))!.state, OrderState.enRoute, reason: 'optimistic again while it is pending');
      await env.outbox.markRejected(op.uuid, code: 'invalid_transition');
      await env.engine.discard((await env.outbox.byUuid(op.uuid))!);
      expect(await env.outbox.byUuid(op.uuid), isNull);
      expect((await env.orders.getOrder(1))!.state, OrderState.assigned);
    });

    test('a claim that lost the race removes the offer and tells the user', () async {
      await env.orders.mergeOffers([TestEnv.orderJson(10, state: 'draft')]);
      await env.orders.claim(10);
      final op = (await env.outbox.all()).single;
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(results: [
            {'uuid': op.uuid, 'status': 'rejected', 'code': 'already_taken', 'message': 'taken'}
          ])));
      final notices = <SyncNotice>[];
      final sub = env.engine.notices.listen(notices.add);
      await env.engine.run();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(notices.map((n) => n.kind), contains(SyncNoticeKind.alreadyTaken));
      expect(await env.orders.getOrder(10), isNull);
      expect(await env.outbox.unresolvedCount(), 0);
    });

    test('a claim that won: the order becomes mine', () async {
      await env.orders.mergeOffers([TestEnv.orderJson(10, state: 'draft')]);
      await env.orders.claim(10);
      expect((await env.orders.watchOffers().first).single.claimPending, isTrue);
      env.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(
            results: [_applied(_opsOf(r).single['uuid'] as String, orderId: 10)],
            orders: [TestEnv.orderJson(10, state: 'assigned')],
            offers: [],
          )));
      await env.engine.run();
      expect(await env.orders.watchOffers().first, isEmpty);
      final mine = await env.orders.watchMine().first;
      expect(mine.single.id, 10);
      expect(mine.single.claimPending, isFalse);
    });
  });

  group('server errors', () {
    test('a 500 keeps the operation with a backoff, the retry sends the same uuid', () async {
      var now = DateTime.utc(2026, 10, 26, 9);
      final e2 = TestEnv(clock: () => now);
      addTearDown(e2.dispose);
      await e2.orders.mergeServerOrder(TestEnv.orderJson(1));
      await e2.orders.setNotes(1, technicianNotes: 'x');
      e2.http.on('POST', '/sync', (r) => FakeResponse.error(500, 'server_error', 'oops'));
      final report = await e2.engine.run();
      expect(report.ok, isFalse);
      expect(report.offline, isFalse);
      final op = (await e2.outbox.all()).single;
      expect(op.attempts, 1);
      expect(op.status, OutboxStatus.pending);
      expect(op.nextAttemptAt!.isAfter(now), isTrue);
      expect(e2.engine.status.phase, SyncPhase.error);

      // Not due: a normal run sends no operation, a forced run ("Sync now") does.
      e2.http.requests.clear();
      e2.http.on('POST', '/sync', (r) => FakeResponse.ok(TestEnv.syncAnswer(results: [for (final o in _opsOf(r)) _applied(o['uuid'] as String)])));
      await e2.engine.run();
      expect(_opsOf(e2.http.where('POST', '/sync').single), isEmpty);
      await e2.engine.run(ignoreBackoff: true);
      expect(_opsOf(e2.http.where('POST', '/sync').last).single['uuid'], op.uuid);
      expect(await e2.outbox.unresolvedCount(), 0);
    });

    test('401 calls the unauthorized callback', () async {
      var called = 0;
      final adapter = FakeAdapter()..on('POST', '/sync', (r) => FakeResponse.error(401, 'unauthorized'));
      final api = ApiClient(ApiSettings(serverUrl: () => 'http://s.test', token: () => 't', languageCode: () => 'ar', onUnauthorized: () => called++), dio: Dio()..httpClientAdapter = adapter);
      final engine = SyncEngine(api: api, db: env.db, outbox: env.outbox, orders: env.orders, catalog: env.catalog, kv: env.kv, deviceId: () => 'd');
      final report = await engine.run();
      expect(report.ok, isFalse);
      expect(called, 1);
      expect(adapter.requests.single.headers['Authorization'], 'Bearer t');
      expect(adapter.requests.single.headers['Accept-Language'], 'ar');
      engine.dispose();
    });
  });

  group('attachments and special operations', () {
    test('photo and signature files are sent as base64 inside the operation', () async {
      final dir = Directory.systemTemp.createTempSync('fsm_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final photo = File('${dir.path}/p.jpg')..writeAsBytesSync([1, 2, 3, 4]);
      final sig = File('${dir.path}/s.png')..writeAsBytesSync([9, 8, 7]);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      final photoUuid = await env.orders.addPhoto(1, filePath: photo.path, kind: 'before', caption: 'c');
      await env.orders.setSignature(1, signerName: 'Ahmed', filePath: sig.path);
      expect((await env.orders.getOrder(1))!.photos.single.uploadState, UploadState.pending);
      answerApplyAll();
      await env.engine.run();
      final ops = _opsOf(env.http.where('POST', '/sync').first);
      final p = ops[0]['payload'] as Map;
      expect(p['image_b64'], base64Encode([1, 2, 3, 4]));
      expect(p.containsKey('file'), isFalse);
      expect(p['photo_uuid'], photoUuid);
      expect(p['kind'], 'before');
      expect((ops[1]['payload'] as Map)['image_b64'], base64Encode([9, 8, 7]));
      expect((ops[1]['payload'] as Map)['signer_name'], 'Ahmed');
      expect((await env.orders.getOrder(1))!.photos.single.uploadState, UploadState.uploaded);
      expect((await env.orders.getOrder(1))!.signature!.uploadState, UploadState.uploaded);
    });

    test('a photo whose file disappeared is rejected locally, not sent', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      await env.orders.addPhoto(1, filePath: '/nonexistent/p.jpg', kind: 'after');
      answerApplyAll();
      await env.engine.run();
      final row = (await env.outbox.all()).single;
      expect(row.status, OutboxStatus.rejected);
      expect(row.lastCode, 'invalid_payload');
      expect((await env.orders.getOrder(1))!.photos.single.uploadState, UploadState.failed);
    });

    test('order_create: the temporary order is replaced and waiting operations get the real id', () async {
      final tempId = await env.orders.createOrder(customerId: 7, customerName: 'Ahmed', serviceTypeId: 1, description: 'AC');
      await env.orders.transition(tempId, OrderState.enRoute);
      final create = (await env.outbox.all()).first;
      env.http.on('POST', '/sync', (r) {
        final ops = _opsOf(r);
        if (ops.length == 1 && ops.single['type'] == 'order_create') {
          expect(ops.single['order_id'], isNull);
          return FakeResponse.ok(TestEnv.syncAnswer(results: [_applied(create.uuid, data: {'order_id': 99})], orders: [TestEnv.orderJson(99, state: 'assigned')]));
        }
        expect(ops.single['order_id'], 99);
        return FakeResponse.ok(TestEnv.syncAnswer(results: [_applied(ops.single['uuid'] as String, orderId: 99)], orders: [TestEnv.orderJson(99, state: 'en_route')]));
      });
      await env.engine.run();
      expect(await env.orders.getOrder(tempId), isNull);
      expect((await env.orders.getOrder(99))!.state, OrderState.enRoute);
      expect(env.http.where('POST', '/sync').length, greaterThanOrEqualTo(2));
      expect(await env.outbox.unresolvedCount(), 0);
    });

    test('invoice answers update the order', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'completed'));
      await env.orders.queueInvoice(1, 'create');
      await env.orders.queueInvoice(1, 'send', email: 'a@b.com');
      env.http.on('POST', '/sync', (r) {
        final ops = _opsOf(r);
        expect(ops.map((o) => (o['payload'] as Map)['action']), ['create', 'send']);
        expect((ops[1]['payload'] as Map)['email'], 'a@b.com');
        return FakeResponse.ok(TestEnv.syncAnswer(results: [
          _applied(ops[0]['uuid'] as String, data: {'invoice_id': 5, 'name': 'INV/1', 'state': 'draft', 'amount_total': 190.0, 'sent': false}),
          _applied(ops[1]['uuid'] as String, data: {'invoice_id': 5, 'name': 'INV/1', 'state': 'posted', 'amount_total': 190.0, 'sent': true}),
        ]));
      });
      await env.engine.run();
      final invoice = (await env.orders.getOrder(1))!.invoice!;
      expect(invoice.name, 'INV/1');
      expect(invoice.state, 'posted');
      expect(invoice.amountTotal, 190.0);
      expect(invoice.sentAt, isNotNull);
    });
  });

  test('only one sync runs at a time; a second request joins it', () async {
    final completer = Completer<FakeResponse>();
    env.http.on('POST', '/sync', (r) => completer.future);
    final a = env.engine.run();
    final b = env.engine.run();
    expect(env.engine.isRunning, isTrue);
    completer.complete(FakeResponse.ok(TestEnv.syncAnswer()));
    await Future.wait([a, b]);
    expect(env.http.where('POST', '/sync').length, lessThanOrEqualTo(2));
  });
}
