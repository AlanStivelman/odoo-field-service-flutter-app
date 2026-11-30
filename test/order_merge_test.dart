import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/orders/data/order_repository.dart';
import 'package:taqnix_fsm_app/features/orders/domain/state_machine.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';
import 'package:taqnix_fsm_app/features/orders/models/order_state.dart';
import 'package:taqnix_fsm_app/features/sync/models/outbox_op.dart';
import 'package:taqnix_fsm_app/features/tracking/domain/tracking_policy.dart';

import 'helpers/test_env.dart';

Map<String, dynamic> _material(String uuid, double qty) => {'uuid': uuid, 'id': 1, 'product_id': 9, 'name': 'Filter', 'qty': qty, 'unit_price': 10.0, 'billable': true};

void main() {
  late TestEnv env;
  setUp(() => env = TestEnv());
  tearDown(() => env.dispose());

  OrderMaterial line(String uuid, double qty) => OrderMaterial(uuid: uuid, productId: 9, name: 'Filter', qty: qty, unitPrice: 10);

  group('materials (client-authoritative)', () {
    test('a pending local line is not overwritten by older server data', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'materials': [_material('m1', 1)]}));
      await env.orders.setMaterial(1, line('m1', 5));
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'materials': [_material('m1', 1)]}));
      expect((await env.orders.getOrder(1))!.materials.single.qty, 5);
    });

    test('once acknowledged, the server value wins again', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      await env.orders.setMaterial(1, line('m1', 5));
      final op = (await env.outbox.all()).single;
      await env.outbox.remove(op.uuid);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'materials': [_material('m1', 6)]}));
      expect((await env.orders.getOrder(1))!.materials.single.qty, 6);
    });

    test('a locally deleted line does not come back while its operation is pending', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'materials': [_material('m1', 1)]}));
      await env.orders.removeMaterial(1, line('m1', 1));
      expect((await env.orders.getOrder(1))!.materials, isEmpty);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'materials': [_material('m1', 1)]}));
      expect((await env.orders.getOrder(1))!.materials, isEmpty);
    });

    test('lines added on the server appear; lines removed on the server disappear', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'materials': [_material('a', 1), _material('b', 2)]}));
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'materials': [_material('b', 2), _material('c', 3)]}));
      final uuids = (await env.orders.getOrder(1))!.materials.map((m) => m.uuid).toSet();
      expect(uuids, {'b', 'c'});
    });

    test('the estimate follows the local lines', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {
        'estimate': {'labor_amount': 100.0, 'materials_amount': 0.0, 'fees_amount': 20.0, 'total': 120.0},
      }));
      await env.orders.setMaterial(1, line('m1', 3));
      final estimate = (await env.orders.getOrder(1))!.estimate!;
      expect(estimate.materialsAmount, 30);
      expect(estimate.total, 150);
    });
  });

  group('notes, checklist, signature, photos', () {
    test('pending notes survive a server answer with older notes', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'technician_notes': 'old'}));
      await env.orders.setNotes(1, technicianNotes: 'new local note');
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'technician_notes': 'old'}));
      expect((await env.orders.getOrder(1))!.technicianNotes, 'new local note');
      await env.outbox.remove((await env.outbox.all()).single.uuid);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'technician_notes': 'server note'}));
      expect((await env.orders.getOrder(1))!.technicianNotes, 'server note');
    });

    test('a ticked checklist item stays ticked until the server has it', () async {
      final check = [
        {'id': 5, 'name': 'Check filters', 'required': true, 'done': false},
        {'id': 6, 'name': 'Clean', 'required': false, 'done': true},
      ];
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'checklist': check}));
      await env.orders.setChecklistItem(1, 5, done: true);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {'checklist': check}));
      final items = (await env.orders.getOrder(1))!.checklist;
      expect(items.firstWhere((i) => i.id == 5).done, isTrue);
      expect(items.firstWhere((i) => i.id == 6).done, isTrue, reason: 'untouched items follow the server');
    });

    test('a signature taken offline is kept; a server signature replaces it once acknowledged', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      await env.orders.setSignature(1, signerName: 'Mr Ahmed', filePath: '/tmp/none.png');
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      expect((await env.orders.getOrder(1))!.signature?.signerName, 'Mr Ahmed');
      expect((await env.orders.getOrder(1))!.signature?.uploadState, UploadState.pending);
      await env.outbox.remove((await env.outbox.all()).single.uuid);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {
        'signature': {'signer_name': 'Mr Ahmed', 'signed_at': '2026-10-26T09:00:00Z', 'url': '/api/fsm/v1/orders/1/signature'},
      }));
      final sig = (await env.orders.getOrder(1))!.signature!;
      expect(sig.uploadState, UploadState.uploaded);
      expect(sig.url, contains('signature'));
    });

    test('photos: local photo with a pending upload survives; server copy merges by uuid', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      final id = await env.orders.addPhoto(1, filePath: '/tmp/none.jpg', kind: 'before', caption: 'cap');
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      var photos = (await env.orders.getOrder(1))!.photos;
      expect(photos.single.uploadState, UploadState.pending);
      await env.outbox.remove((await env.outbox.all()).single.uuid);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, extra: {
        'photos': [
          {'uuid': id, 'id': 4, 'kind': 'before', 'caption': 'cap', 'thumb_url': '/t', 'url': '/u'},
        ],
      }));
      photos = (await env.orders.getOrder(1))!.photos;
      expect(photos.single.uploadState, UploadState.uploaded);
      expect(photos.single.serverId, 4);
      expect(photos.single.filePath, '/tmp/none.jpg', reason: 'the local file is still shown');
    });
  });

  group('state (server-authoritative, pending transitions replayed)', () {
    test('a pending transition shows in the effective state, the server state stays visible', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      await env.orders.transition(1, OrderState.enRoute, fix: Fix(lat: 1, lng: 2, time: fixTime));
      final o = (await env.orders.getOrder(1))!;
      expect(o.state, OrderState.enRoute);
      expect(o.serverState, OrderState.assigned);
      expect(o.pendingStateChange, isTrue);
      // The server repeats the old state: our pending transition is replayed on top.
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      expect((await env.orders.getOrder(1))!.state, OrderState.enRoute);
    });

    test('if the server moved on, only still-valid pending transitions apply', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      await env.orders.transition(1, OrderState.enRoute);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'in_progress'));
      expect((await env.orders.getOrder(1))!.state, OrderState.inProgress);
    });

    test('invalid transitions are refused locally', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      expect(() => env.orders.transition(1, OrderState.completed), throwsA(isA<InvalidTransitionException>()));
      expect((await env.outbox.all()), isEmpty);
    });

    test('completing is refused while requirements are missing', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'in_progress', extra: {'required': {'signature': true}}));
      final order = (await env.orders.getOrder(1))!;
      final missing = OrderStateMachine.missingForCompletion(order);
      expect(missing, [Requirement.signature]);
      expect(() => env.orders.transition(1, OrderState.completed, missing: missing), throwsA(isA<MissingRequirementsException>()));
      await env.orders.setSignature(1, signerName: 'A', filePath: '/tmp/s.png');
      final after = OrderStateMachine.missingForCompletion((await env.orders.getOrder(1))!);
      expect(after, isEmpty);
      await env.orders.transition(1, OrderState.completed, missing: after);
      expect((await env.orders.getOrder(1))!.state, OrderState.completed);
    });

    test('a transition writes a local event with the device time and position', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      final op = await env.orders.transition(1, OrderState.enRoute, fix: Fix(lat: 25.1, lng: 55.2, accuracy: 8, time: DateTime.utc(2026)), source: 'geofence');
      final order = (await env.orders.getOrder(1))!;
      final event = order.events.single;
      expect(event.uuid, op.uuid);
      expect(event.local, isTrue);
      expect(event.latitude, 25.1);
      expect(event.source, 'geofence');
      expect(op.payload['source'], 'geofence');
      expect(op.payload['lat'], 25.1);
      expect(op.payload['accuracy'], 8);
      expect(op.deviceTime, DateTime.utc(2026, 10, 26, 9));
    });

    test('server events replace local events; local events of pending operations stay', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      final op = await env.orders.transition(1, OrderState.enRoute);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned', extra: {
        'events': [
          {'uuid': 'srv-1', 'from': 'draft', 'to': 'assigned', 'at': '2026-10-26T07:00:00Z'},
        ],
      }));
      var events = (await env.orders.getOrder(1))!.events;
      expect(events.map((e) => e.uuid).toSet(), {'srv-1', op.uuid});
      // acknowledged and the server now knows the same event under the same uuid
      await env.outbox.remove(op.uuid);
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'en_route', extra: {
        'events': [
          {'uuid': 'srv-1', 'from': 'draft', 'to': 'assigned', 'at': '2026-10-26T07:00:00Z'},
          {'uuid': op.uuid, 'from': 'assigned', 'to': 'en_route', 'at': '2026-10-26T09:00:00Z'},
        ],
      }));
      events = (await env.orders.getOrder(1))!.events;
      expect(events.length, 2);
      expect(events.every((e) => !e.local), isTrue);
    });

    test('a rejected transition drops its optimistic state and event', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'assigned'));
      final op = await env.orders.transition(1, OrderState.enRoute);
      await env.outbox.markRejected(op.uuid, code: 'invalid_transition');
      await env.orders.recomputeState(1);
      final o = (await env.orders.getOrder(1))!;
      expect(o.state, OrderState.assigned);
      expect(o.events, isEmpty);
    });
  });

  group('assignment', () {
    test('orders no longer mine are dropped, or flagged while operations are pending', () async {
      await env.orders.mergeServerOrder(TestEnv.orderJson(1));
      await env.orders.mergeServerOrder(TestEnv.orderJson(2));
      await env.orders.setNotes(2, technicianNotes: 'x');
      await env.orders.removeOrders([1, 2]);
      expect(await env.orders.getOrder(1), isNull);
      final two = (await env.orders.getOrder(2))!;
      expect(two.removed, isTrue);
    });

    test('offers are replaced as a set; my claims stay until answered', () async {
      await env.orders.mergeOffers([TestEnv.orderJson(10, state: 'draft', extra: {'distance_km': 3.2}), TestEnv.orderJson(11, state: 'draft')]);
      expect((await env.orders.watchOffers().first).map((o) => o.id).toSet(), {10, 11});
      await env.orders.claim(10);
      await env.orders.mergeOffers([TestEnv.orderJson(11, state: 'draft')]);
      final offers = await env.orders.watchOffers().first;
      expect(offers.map((o) => o.id).toSet(), {10, 11}, reason: '10 is being claimed');
      expect(offers.firstWhere((o) => o.id == 10).claimPending, isTrue);
      expect(offers.firstWhere((o) => o.id == 10).distanceKm, 3.2);
    });

    test('an offer that became mine is not listed as an offer any more', () async {
      await env.orders.mergeOffers([TestEnv.orderJson(10, state: 'draft')]);
      await env.orders.mergeServerOrder(TestEnv.orderJson(10, state: 'assigned'));
      await env.orders.mergeOffers([TestEnv.orderJson(10, state: 'draft')]);
      expect(await env.orders.watchOffers().first, isEmpty);
      expect((await env.orders.watchMine().first).map((o) => o.id), [10]);
    });
  });

  test('orders created offline have a negative id and queue order_create', () async {
    final id = await env.orders.createOrder(customerId: 7, customerName: 'Ahmed', serviceTypeId: 1, serviceTypeName: 'Repair', description: 'AC');
    expect(id, isNegative);
    final op = (await env.outbox.all()).single;
    expect(op.type, OpType.orderCreate);
    expect(op.payload['client_ref'], op.uuid);
    expect((await env.orders.getOrder(id))!.isLocalDraft, isTrue);
  });
}

final fixTime = DateTime.utc(2026);
