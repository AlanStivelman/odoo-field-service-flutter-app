import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/json_utils.dart';
import '../../sync/data/outbox_repository.dart';
import '../../sync/models/outbox_op.dart';
import '../../tracking/domain/tracking_policy.dart' show Fix;
import '../domain/state_machine.dart';
import '../models/order.dart';
import '../models/order_state.dart';

/// Thrown when a local action is not allowed by the state machine.
class InvalidTransitionException implements Exception {
  InvalidTransitionException(this.from, this.to);
  final OrderState from;
  final OrderState to;
  @override
  String toString() => 'Invalid transition ${from.code} -> ${to.code}';
}

/// Thrown when completing is blocked by missing requirements.
class MissingRequirementsException implements Exception {
  MissingRequirementsException(this.missing);
  final List<Requirement> missing;
  @override
  String toString() => 'Missing requirements: ${missing.map((e) => e.name).join(', ')}';
}

/// The unresolved operations of one order, grouped for the merge rules.
class _Pending {
  _Pending(List<OutboxOp> ops) {
    for (final op in ops) {
      final inFlight = op.status.isInFlight;
      switch (op.type) {
        case OpType.transition:
          if (inFlight) {
            transitions.add(OrderState.parse(asString(op.payload['to'])));
            transitionUuids.add(op.uuid);
          }
        case OpType.materialSet:
          materials.add(asString(op.payload['line_uuid']));
        case OpType.photoAdd:
          photos.add(asString(op.payload['photo_uuid']));
        case OpType.signatureSet:
          signature = true;
        case OpType.notesSet:
          notes = true;
        case OpType.checklistSet:
          checklist.add(asInt(op.payload['item_id']));
        case OpType.claim:
          if (inFlight) claim = true;
        default:
          break;
      }
    }
  }

  final List<OrderState> transitions = [];
  final Set<String> transitionUuids = {};
  final Set<String> materials = {};
  final Set<String> photos = {};
  final Set<int> checklist = {};
  bool signature = false;
  bool notes = false;
  bool claim = false;
}

/// Reads orders from the local database and applies both local actions and server answers to it.
///
/// Merge rules (see README, "Offline rules and conflict policy"):
/// * assignment and state are server-authoritative (my pending transitions are replayed on top of the server state);
/// * time, materials, photos, signature, notes and checklist are client-authoritative: a row touched by an operation
///   that is still in the outbox is never overwritten by server data.
class OrderRepository {
  OrderRepository(this._db, this._outbox, {DateTime Function()? clock, Uuid? uuid})
      : _clock = clock ?? DateTime.now,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final OutboxRepository _outbox;
  final DateTime Function() _clock;
  final Uuid _uuid;

  // ================================================================== reads

  Stream<List<Order>> watchMine() => (_db.select(_db.orders)..where((t) => t.assigned.equals(true))).watch().map(_listFromRows);

  Stream<List<Order>> watchOffers() => (_db.select(_db.orders)..where((t) => t.assigned.equals(false))).watch().map(_listFromRows);

  Future<List<Order>> mine() async => _listFromRows(await (_db.select(_db.orders)..where((t) => t.assigned.equals(true))).get());

  /// One order with all its merged child data; re-emits when any related table changes.
  Stream<Order?> watchOrder(int id) {
    return _db
        .customSelect(
          'SELECT 1',
          readsFrom: {
            _db.orders,
            _db.orderMaterials,
            _db.orderPhotos,
            _db.orderSignatures,
            _db.orderChecklist,
            _db.orderTimeLogs,
            _db.orderEvents,
          },
        )
        .watch()
        .asyncMap((_) => getOrder(id));
  }

  Future<Order?> getOrder(int id) async {
    final row = await (_db.select(_db.orders)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final materials = await (_db.select(_db.orderMaterials)..where((t) => t.orderId.equals(id))).get();
    final photos = await (_db.select(_db.orderPhotos)..where((t) => t.orderId.equals(id))).get();
    final signature = await (_db.select(_db.orderSignatures)..where((t) => t.orderId.equals(id))).getSingleOrNull();
    final checklist = await (_db.select(_db.orderChecklist)
          ..where((t) => t.orderId.equals(id))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    final logs = await (_db.select(_db.orderTimeLogs)..where((t) => t.orderId.equals(id))).get();
    final events = await (_db.select(_db.orderEvents)..where((t) => t.orderId.equals(id))).get();

    final base = _fromRow(row);
    final mats = materials.map(_materialFromRow).toList()..sort((a, b) => a.name.compareTo(b.name));
    var estimate = base.estimate;
    if (estimate != null) {
      final sum = mats.fold<double>(0, (s, m) => s + m.subtotal);
      estimate = estimate.withMaterials(sum);
    }
    return base.copyWith(
      materials: mats,
      photos: photos.map(_photoFromRow).toList()..sort((a, b) => (a.takenAt ?? DateTime(0)).compareTo(b.takenAt ?? DateTime(0))),
      signature: signature == null ? null : _signatureFromRow(signature),
      clearSignature: signature == null,
      checklist: checklist.map((c) => ChecklistItem(id: c.itemId, name: c.name, required: c.required, done: c.done, note: c.note)).toList(),
      timeLogs: logs
          .map((l) => TimeLog(uuid: l.uuid, kind: l.kind, startedAt: l.startedAt?.toUtc(), endedAt: l.endedAt?.toUtc(), seconds: l.seconds, reason: l.reason))
          .toList(),
      events: events.map(_eventFromRow).toList(),
      estimate: estimate,
    );
  }

  /// Orders for which the technician is on the way, on site or working (drives tracking and geofencing).
  Stream<List<Order>> watchActive() => watchMine().map((l) => l.where((o) => !o.removed && o.state.isActive).toList());

  // ================================================================== local actions

  /// Moves an order to [to]: writes the local state and event and queues a `transition` operation.
  /// Throws [InvalidTransitionException] / [MissingRequirementsException].
  ///
  /// [missing] are the requirements the caller computed for completion (see `OrderStateMachine.missingForCompletion`).
  Future<OutboxOp> transition(
    int orderId,
    OrderState to, {
    Fix? fix,
    String source = 'manual',
    int? reasonId,
    String? note,
    bool allowRelease = false,
    List<Requirement> missing = const [],
    DateTime? at,
  }) {
    return _db.transaction(() async {
      final order = await getOrder(orderId);
      if (order == null) throw StateError('Order $orderId not found');
      if (!OrderStateMachine.canTransition(order.state, to, allowRelease: allowRelease)) {
        throw InvalidTransitionException(order.state, to);
      }
      if (to == OrderState.completed && missing.isNotEmpty) throw MissingRequirementsException(missing);
      final time = (at ?? _clock()).toUtc();
      final payload = <String, dynamic>{
        'to': to.code,
        'lat': fix?.lat,
        'lng': fix?.lng,
        'accuracy': fix?.accuracy,
        'source': source,
        if (reasonId != null) 'reason_id': reasonId,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      };
      final op = await _outbox.enqueue(type: OpType.transition, orderId: orderId, payload: payload, deviceTime: time);
      await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(OrdersCompanion(state: Value(to.code)));
      await _db.into(_db.orderEvents).insertOnConflictUpdate(OrderEventsCompanion.insert(
            uuid: op.uuid,
            orderId: orderId,
            fromState: Value(order.state.code),
            toState: to.code,
            at: time,
            latitude: Value(fix?.lat),
            longitude: Value(fix?.lng),
            accuracy: Value(fix?.accuracy),
            source: Value(source),
            local: const Value(true),
          ));
      return op;
    });
  }

  /// Technician or customer notes. Last writer wins on the server.
  Future<void> setNotes(int orderId, {String? technicianNotes, String? customerFeedback}) {
    return _db.transaction(() async {
      await _patchJson(orderId, (m) {
        if (technicianNotes != null) m['technician_notes'] = technicianNotes;
        if (customerFeedback != null) m['customer_feedback'] = customerFeedback;
      });
      await _outbox.enqueue(type: OpType.notesSet, orderId: orderId, payload: {
        if (technicianNotes != null) 'technician_notes': technicianNotes,
        if (customerFeedback != null) 'customer_feedback': customerFeedback,
      });
    });
  }

  Future<void> setChecklistItem(int orderId, int itemId, {required bool done, String? note}) {
    return _db.transaction(() async {
      await (_db.update(_db.orderChecklist)..where((t) => t.orderId.equals(orderId) & t.itemId.equals(itemId))).write(
        OrderChecklistCompanion(done: Value(done), note: note == null ? const Value.absent() : Value(note)),
      );
      await _outbox.enqueue(type: OpType.checklistSet, orderId: orderId, payload: {
        'item_id': itemId,
        'done': done,
        if (note != null) 'note': note,
      });
    });
  }

  /// Adds or changes a material line (`material_set`). [sendPrice] is true only when the technician may edit prices.
  Future<void> setMaterial(int orderId, OrderMaterial line, {bool sendPrice = false}) {
    return _db.transaction(() async {
      await _db.into(_db.orderMaterials).insertOnConflictUpdate(OrderMaterialsCompanion.insert(
            uuid: line.uuid,
            orderId: orderId,
            serverId: Value(line.serverId),
            productId: line.productId,
            name: Value(line.name),
            defaultCode: Value(line.defaultCode),
            barcode: Value(line.barcode),
            qty: Value(line.qty),
            uom: Value(line.uom),
            unitPrice: Value(line.unitPrice),
            billable: Value(line.billable),
            note: Value(line.note),
            consumed: Value(line.consumed),
            updatedAt: _clock().toUtc(),
          ));
      await _outbox.enqueue(type: OpType.materialSet, orderId: orderId, payload: {
        'line_uuid': line.uuid,
        'product_id': line.productId,
        'qty': line.qty,
        if (sendPrice) 'unit_price': line.unitPrice,
        'billable': line.billable,
        if (line.note.isNotEmpty) 'note': line.note,
        if (line.barcode.isNotEmpty) 'barcode': line.barcode,
      });
    });
  }

  Future<void> removeMaterial(int orderId, OrderMaterial line) {
    return _db.transaction(() async {
      await (_db.delete(_db.orderMaterials)..where((t) => t.uuid.equals(line.uuid))).go();
      await _outbox.enqueue(type: OpType.materialSet, orderId: orderId, payload: {
        'line_uuid': line.uuid,
        'product_id': line.productId,
        'qty': 0,
        'billable': line.billable,
        'deleted': true,
      });
    });
  }

  /// Stores a photo taken on this device ([filePath] is already compressed) and queues its upload.
  Future<String> addPhoto(int orderId, {required String filePath, required String kind, String caption = '', Fix? fix}) {
    return _db.transaction(() async {
      final photoUuid = _uuid.v4();
      final takenAt = _clock().toUtc();
      await _db.into(_db.orderPhotos).insert(OrderPhotosCompanion.insert(
            uuid: photoUuid,
            orderId: orderId,
            kind: Value(kind),
            caption: Value(caption),
            takenAt: Value(takenAt),
            filePath: Value(filePath),
            uploadState: Value(UploadState.pending.name),
            latitude: Value(fix?.lat),
            longitude: Value(fix?.lng),
          ));
      await _outbox.enqueue(type: OpType.photoAdd, orderId: orderId, payload: {
        'photo_uuid': photoUuid,
        'kind': kind,
        'file': filePath,
        if (caption.isNotEmpty) 'caption': caption,
        if (fix != null) 'lat': fix.lat,
        if (fix != null) 'lng': fix.lng,
        'taken_at': formatApiDate(takenAt),
      });
      return photoUuid;
    });
  }

  Future<void> setSignature(int orderId, {required String signerName, required String filePath, Fix? fix}) {
    return _db.transaction(() async {
      final signedAt = _clock().toUtc();
      final old = await (_db.select(_db.orderSignatures)..where((t) => t.orderId.equals(orderId))).getSingleOrNull();
      if (old?.filePath != null && old!.filePath != filePath) _deleteFile(old.filePath);
      await _db.into(_db.orderSignatures).insertOnConflictUpdate(OrderSignaturesCompanion.insert(
            orderId: Value(orderId),
            signerName: Value(signerName),
            signedAt: Value(signedAt),
            filePath: Value(filePath),
            uploadState: Value(UploadState.pending.name),
          ));
      await _outbox.enqueue(type: OpType.signatureSet, orderId: orderId, payload: {
        'signer_name': signerName,
        'file': filePath,
        if (fix != null) 'lat': fix.lat,
        if (fix != null) 'lng': fix.lng,
        'signed_at': formatApiDate(signedAt),
      });
    });
  }

  /// "Accept" on an offered job.
  Future<void> claim(int orderId, {Fix? fix}) {
    return _db.transaction(() async {
      await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(const OrdersCompanion(claimPending: Value(true)));
      await _outbox.enqueue(type: OpType.claim, orderId: orderId, payload: {'lat': fix?.lat, 'lng': fix?.lng});
    });
  }

  Future<void> decline(int orderId, {String? reason}) {
    return _db.transaction(() async {
      await _outbox.enqueue(type: OpType.decline, orderId: orderId, payload: {if (reason != null && reason.isNotEmpty) 'reason': reason});
      // The job leaves my list at once; if the server refuses, discarding the issue refetches it.
      await _deleteOrder(orderId);
    });
  }

  Future<void> queueInvoice(int orderId, String action, {String? email, String? message}) {
    return _outbox.enqueue(type: OpType.invoice, orderId: orderId, payload: {
      'action': action,
      if (email != null && email.isNotEmpty) 'email': email,
      if (message != null && message.isNotEmpty) 'message': message,
    });
  }

  /// Creates an order on the device (`order_create`). The row has a negative id until the server confirms it.
  Future<int> createOrder({
    int? customerId,
    Map<String, dynamic>? newCustomer,
    required int serviceTypeId,
    String serviceTypeName = '',
    String serviceTypeColor = '',
    String customerName = '',
    required String description,
    Fix? fix,
    DateTime? scheduledStart,
  }) {
    return _db.transaction(() async {
      final opUuid = _uuid.v4();
      final now = _clock().toUtc();
      final tempId = -(now.millisecondsSinceEpoch % 2000000000) - 1;
      final json = <String, dynamic>{
        'id': tempId,
        'name': '',
        'state': 'assigned',
        'priority': 0,
        'service_type': {'id': serviceTypeId, 'name': serviceTypeName, 'color': serviceTypeColor},
        'customer': {'id': customerId ?? 0, 'name': customerName.isNotEmpty ? customerName : asString(newCustomer?['name'])},
        'address': {'text': ''},
        'latitude': fix?.lat,
        'longitude': fix?.lng,
        'description': description,
        'scheduled_start': formatApiDate(scheduledStart ?? now),
        'updated_at': formatApiDate(now),
      };
      await _db.into(_db.orders).insertOnConflictUpdate(OrdersCompanion.insert(
            id: Value(tempId),
            name: const Value(''),
            state: 'assigned',
            serverState: 'assigned',
            scheduledStart: Value((scheduledStart ?? now).toUtc()),
            updatedAt: Value(now),
            latitude: Value(fix?.lat),
            longitude: Value(fix?.lng),
            json: jsonEncode(json),
          ));
      await _outbox.enqueue(
        type: OpType.orderCreate,
        orderId: tempId,
        uuid: opUuid,
        payload: {
          'client_ref': opUuid,
          if (customerId != null) 'customer_id': customerId,
          if (customerId == null && newCustomer != null) 'customer': newCustomer,
          'service_type_id': serviceTypeId,
          'description': description,
          if (fix != null) 'lat': fix.lat,
          if (fix != null) 'lng': fix.lng,
          if (scheduledStart != null) 'scheduled_start': formatApiDate(scheduledStart),
        },
      );
      return tempId;
    });
  }

  // ================================================================== applying server data

  /// Merges one order received from the server. Pending operations always win for client-authoritative data.
  Future<void> mergeServerOrder(Map<String, dynamic> json, {bool assigned = true}) {
    return _db.transaction(() async {
      final id = asInt(json['id']);
      if (id == 0) return;
      final pending = _Pending(await _outbox.unresolvedForOrder(id));
      final existing = await (_db.select(_db.orders)..where((t) => t.id.equals(id))).getSingleOrNull();
      final serverOrder = Order.fromJson(json);
      final serverState = serverOrder.state;
      var effective = serverState;
      if (assigned) effective = OrderStateMachine.replay(serverState, pending.transitions);

      // Local notes survive until the server has seen them.
      final merged = Map<String, dynamic>.from(json);
      if (pending.notes && existing != null) {
        final old = asMap(_decode(existing.json));
        merged['technician_notes'] = old['technician_notes'] ?? merged['technician_notes'];
        merged['customer_feedback'] = old['customer_feedback'] ?? merged['customer_feedback'];
      }

      await _db.into(_db.orders).insertOnConflictUpdate(OrdersCompanion(
            id: Value(id),
            name: Value(serverOrder.name),
            state: Value(effective.code),
            serverState: Value(serverState.code),
            scheduledStart: Value(serverOrder.scheduledStart),
            updatedAt: Value(serverOrder.updatedAt),
            priority: Value(serverOrder.priority),
            assigned: Value(assigned),
            claimPending: Value(!assigned && pending.claim),
            removed: const Value(false),
            latitude: Value(serverOrder.latitude),
            longitude: Value(serverOrder.longitude),
            distanceKm: Value(serverOrder.distanceKm),
            json: Value(jsonEncode(merged)),
          ));

      // Offers carry no child data.
      if (!assigned) return;

      await _mergeMaterials(id, serverOrder.materials, merged['materials'] != null, pending);
      await _mergePhotos(id, serverOrder.photos, merged['photos'] != null, pending);
      await _mergeSignature(id, serverOrder.signature, merged.containsKey('signature'), pending);
      await _mergeChecklist(id, serverOrder.checklist, merged['checklist'] != null, pending);
      await _mergeTimeAndEvents(id, serverOrder, merged, pending);
    });
  }

  Future<void> _mergeMaterials(int id, List<OrderMaterial> server, bool present, _Pending pending) async {
    if (!present) return;
    final local = await (_db.select(_db.orderMaterials)..where((t) => t.orderId.equals(id))).get();
    final serverIds = server.map((m) => m.uuid).toSet();
    for (final m in server) {
      if (pending.materials.contains(m.uuid)) continue; // local wins
      await _db.into(_db.orderMaterials).insertOnConflictUpdate(OrderMaterialsCompanion.insert(
            uuid: m.uuid,
            orderId: id,
            serverId: Value(m.serverId),
            productId: m.productId,
            name: Value(m.name),
            defaultCode: Value(m.defaultCode),
            barcode: Value(m.barcode),
            qty: Value(m.qty),
            uom: Value(m.uom),
            unitPrice: Value(m.unitPrice),
            billable: Value(m.billable),
            note: Value(m.note),
            consumed: Value(m.consumed),
            updatedAt: _clock().toUtc(),
          ));
    }
    for (final l in local) {
      if (!serverIds.contains(l.uuid) && !pending.materials.contains(l.uuid)) {
        await (_db.delete(_db.orderMaterials)..where((t) => t.uuid.equals(l.uuid))).go();
      }
    }
  }

  Future<void> _mergePhotos(int id, List<OrderPhoto> server, bool present, _Pending pending) async {
    if (!present) return;
    final local = {for (final r in await (_db.select(_db.orderPhotos)..where((t) => t.orderId.equals(id))).get()) r.uuid: r};
    final serverIds = server.map((p) => p.uuid).toSet();
    for (final p in server) {
      final row = local[p.uuid];
      if (row != null && pending.photos.contains(p.uuid)) continue;
      if (row != null) {
        await (_db.update(_db.orderPhotos)..where((t) => t.uuid.equals(p.uuid))).write(OrderPhotosCompanion(
          serverId: Value(p.serverId),
          kind: Value(p.kind),
          caption: Value(p.caption),
          thumbUrl: Value(p.thumbUrl),
          url: Value(p.url),
          uploadState: Value(UploadState.uploaded.name),
        ));
      } else {
        await _db.into(_db.orderPhotos).insert(OrderPhotosCompanion.insert(
              uuid: p.uuid,
              orderId: id,
              serverId: Value(p.serverId),
              kind: Value(p.kind),
              caption: Value(p.caption),
              takenAt: Value(p.takenAt),
              thumbUrl: Value(p.thumbUrl),
              url: Value(p.url),
              uploadState: Value(UploadState.uploaded.name),
            ));
      }
    }
    for (final entry in local.entries) {
      if (!serverIds.contains(entry.key) && !pending.photos.contains(entry.key)) {
        await (_db.delete(_db.orderPhotos)..where((t) => t.uuid.equals(entry.key))).go();
        _deleteFile(entry.value.filePath);
      }
    }
  }

  Future<void> _mergeSignature(int id, SignatureInfo? server, bool present, _Pending pending) async {
    if (pending.signature || !present) return;
    final existing = await (_db.select(_db.orderSignatures)..where((t) => t.orderId.equals(id))).getSingleOrNull();
    if (server == null) {
      if (existing != null) {
        await (_db.delete(_db.orderSignatures)..where((t) => t.orderId.equals(id))).go();
        _deleteFile(existing.filePath);
      }
      return;
    }
    await _db.into(_db.orderSignatures).insertOnConflictUpdate(OrderSignaturesCompanion.insert(
          orderId: Value(id),
          signerName: Value(server.signerName),
          signedAt: Value(server.signedAt),
          url: Value(server.url),
          filePath: Value(existing?.filePath),
          uploadState: Value(UploadState.uploaded.name),
        ));
  }

  Future<void> _mergeChecklist(int id, List<ChecklistItem> server, bool present, _Pending pending) async {
    if (!present) return;
    final local = {for (final r in await (_db.select(_db.orderChecklist)..where((t) => t.orderId.equals(id))).get()) r.itemId: r};
    final serverIds = server.map((c) => c.id).toSet();
    var position = 0;
    for (final c in server) {
      final row = local[c.id];
      final keepLocal = pending.checklist.contains(c.id) && row != null;
      await _db.into(_db.orderChecklist).insertOnConflictUpdate(OrderChecklistCompanion.insert(
            orderId: id,
            itemId: c.id,
            name: Value(c.name),
            required: Value(c.required),
            done: Value(keepLocal ? row.done : c.done),
            note: Value(keepLocal ? row.note : c.note),
            position: Value(position++),
          ));
    }
    for (final other in local.keys) {
      if (!serverIds.contains(other)) {
        await (_db.delete(_db.orderChecklist)..where((t) => t.orderId.equals(id) & t.itemId.equals(other))).go();
      }
    }
  }

  Future<void> _mergeTimeAndEvents(int id, Order server, Map<String, dynamic> raw, _Pending pending) async {
    if (raw['time_logs'] != null) {
      await (_db.delete(_db.orderTimeLogs)..where((t) => t.orderId.equals(id))).go();
      for (final l in server.timeLogs) {
        if (l.uuid.isEmpty) continue;
        await _db.into(_db.orderTimeLogs).insertOnConflictUpdate(OrderTimeLogsCompanion.insert(
              uuid: l.uuid,
              orderId: id,
              kind: Value(l.kind),
              startedAt: Value(l.startedAt),
              endedAt: Value(l.endedAt),
              seconds: Value(l.seconds),
              reason: Value(l.reason),
            ));
      }
    }
    if (raw['events'] != null) {
      // Server events replace everything the server knows; local events of operations still on their way stay.
      final rows = await (_db.select(_db.orderEvents)..where((t) => t.orderId.equals(id))).get();
      final serverIds = server.events.map((e) => e.uuid).toSet();
      for (final r in rows) {
        final keep = r.local && pending.transitionUuids.contains(r.uuid) && !serverIds.contains(r.uuid);
        if (!keep) await (_db.delete(_db.orderEvents)..where((t) => t.uuid.equals(r.uuid))).go();
      }
      for (final e in server.events) {
        if (e.uuid.isEmpty) continue;
        await _db.into(_db.orderEvents).insertOnConflictUpdate(OrderEventsCompanion.insert(
              uuid: e.uuid,
              orderId: id,
              fromState: Value(e.from),
              toState: e.to,
              at: e.at,
              latitude: Value(e.latitude),
              longitude: Value(e.longitude),
              accuracy: Value(e.accuracy),
              source: Value(e.source),
              by: Value(e.by),
              local: const Value(false),
            ));
      }
    }
  }

  /// Replaces the set of open offers. Offers I am claiming stay until the server answers.
  Future<void> mergeOffers(List<Map<String, dynamic>> offers) {
    return _db.transaction(() async {
      final ids = <int>{};
      for (final json in offers) {
        final id = asInt(json['id']);
        if (id == 0) continue;
        final existing = await (_db.select(_db.orders)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing != null && existing.assigned) continue; // already mine
        ids.add(id);
        await mergeServerOrder(json, assigned: false);
      }
      final stale = await (_db.select(_db.orders)..where((t) => t.assigned.equals(false))).get();
      for (final row in stale) {
        if (!ids.contains(row.id) && !row.claimPending) await _deleteOrder(row.id);
      }
    });
  }

  /// Orders that are not mine any more (reassigned or cancelled by the dispatcher). They stay visible, flagged,
  /// while operations for them are still in the outbox.
  Future<void> removeOrders(Iterable<int> ids) {
    return _db.transaction(() async {
      for (final id in ids) {
        final ops = await _outbox.unresolvedForOrder(id);
        final row = await (_db.select(_db.orders)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (row == null) continue;
        if (ops.isEmpty) {
          await _deleteOrder(id);
        } else {
          await (_db.update(_db.orders)..where((t) => t.id.equals(id))).write(const OrdersCompanion(removed: Value(true)));
        }
      }
    });
  }

  /// Offers that failed (`already_taken`) disappear from the list.
  Future<void> dropOffer(int orderId) => _db.transaction(() => _deleteOrder(orderId));

  Future<void> clearClaimPending(int orderId) =>
      (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(const OrdersCompanion(claimPending: Value(false)));

  /// Re-computes the effective state of an order from its server state and the transitions still in the outbox
  /// (call it after an operation was rejected or discarded).
  Future<void> recomputeState(int orderId) {
    return _db.transaction(() async {
      final row = await (_db.select(_db.orders)..where((t) => t.id.equals(orderId))).getSingleOrNull();
      if (row == null) return;
      final pending = _Pending(await _outbox.unresolvedForOrder(orderId));
      final effective = OrderStateMachine.replay(OrderState.parse(row.serverState), pending.transitions);
      await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(OrdersCompanion(state: Value(effective.code)));
      // Local events whose operation is gone must not keep counting as work time.
      final events = await (_db.select(_db.orderEvents)..where((t) => t.orderId.equals(orderId) & t.local.equals(true))).get();
      for (final e in events) {
        if (!pending.transitionUuids.contains(e.uuid)) {
          await (_db.delete(_db.orderEvents)..where((t) => t.uuid.equals(e.uuid))).go();
        }
      }
    });
  }

  /// A transition was acknowledged: the local event is replaced by the server's copy on the next merge.
  Future<void> acknowledgeEvent(String opUuid) =>
      (_db.delete(_db.orderEvents)..where((t) => t.uuid.equals(opUuid) & t.local.equals(true))).go();

  Future<void> setPhotoState(String photoUuid, UploadState state) =>
      (_db.update(_db.orderPhotos)..where((t) => t.uuid.equals(photoUuid))).write(OrderPhotosCompanion(uploadState: Value(state.name)));

  Future<void> setSignatureState(int orderId, UploadState state) =>
      (_db.update(_db.orderSignatures)..where((t) => t.orderId.equals(orderId))).write(OrderSignaturesCompanion(uploadState: Value(state.name)));

  /// Writes the answer of an applied `invoice` operation into the order JSON.
  Future<void> applyInvoiceResult(int orderId, Map<String, dynamic> data) {
    return _patchJson(orderId, (m) {
      final old = asMap(m['invoice']);
      m['invoice'] = {
        ...old,
        'id': data['invoice_id'] ?? old['id'],
        'name': data['name'] ?? old['name'],
        'state': data['state'] ?? old['state'],
        'amount_total': data['amount_total'] ?? old['amount_total'],
        if (data['sent'] == true) 'sent_at': formatApiDate(_clock()),
        'pdf_url': old['pdf_url'] ?? '/api/fsm/v1/orders/$orderId/invoice.pdf',
      };
    });
  }

  /// After the server created an order that was made offline: later operations get the real id and the temporary row goes.
  Future<void> replaceTempOrder(int tempId, int realId) {
    return _db.transaction(() async {
      await _outbox.remapOrderId(tempId, realId);
      await _deleteOrder(tempId);
    });
  }

  /// Removes everything stored for an order (and its local photo files).
  Future<void> deleteOrderData(int orderId) => _db.transaction(() => _deleteOrder(orderId));

  // ================================================================== helpers

  Future<void> _deleteOrder(int id) async {
    final photos = await (_db.select(_db.orderPhotos)..where((t) => t.orderId.equals(id))).get();
    final sig = await (_db.select(_db.orderSignatures)..where((t) => t.orderId.equals(id))).getSingleOrNull();
    for (final p in photos) {
      _deleteFile(p.filePath);
    }
    _deleteFile(sig?.filePath);
    await (_db.delete(_db.orderMaterials)..where((t) => t.orderId.equals(id))).go();
    await (_db.delete(_db.orderPhotos)..where((t) => t.orderId.equals(id))).go();
    await (_db.delete(_db.orderSignatures)..where((t) => t.orderId.equals(id))).go();
    await (_db.delete(_db.orderChecklist)..where((t) => t.orderId.equals(id))).go();
    await (_db.delete(_db.orderTimeLogs)..where((t) => t.orderId.equals(id))).go();
    await (_db.delete(_db.orderEvents)..where((t) => t.orderId.equals(id))).go();
    await (_db.delete(_db.orders)..where((t) => t.id.equals(id))).go();
  }

  Future<void> _patchJson(int id, void Function(Map<String, dynamic>) patch) async {
    final row = await (_db.select(_db.orders)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final map = Map<String, dynamic>.from(asMap(_decode(row.json)));
    patch(map);
    await (_db.update(_db.orders)..where((t) => t.id.equals(id))).write(OrdersCompanion(json: Value(jsonEncode(map))));
  }

  static void _deleteFile(String? path) {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }

  static Object? _decode(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }

  List<Order> _listFromRows(List<OrderRow> rows) => rows.map(_fromRow).toList(growable: false);

  Order _fromRow(OrderRow row) {
    final base = Order.fromJson(asMap(_decode(row.json)));
    return base.copyWith(
      state: OrderState.parse(row.state),
      serverState: OrderState.parse(row.serverState),
      assigned: row.assigned,
      claimPending: row.claimPending,
      removed: row.removed,
      distanceKm: row.distanceKm,
    );
  }

  OrderMaterial _materialFromRow(MaterialRow r) => OrderMaterial(
        uuid: r.uuid,
        serverId: r.serverId,
        productId: r.productId,
        name: r.name,
        defaultCode: r.defaultCode,
        barcode: r.barcode,
        qty: r.qty,
        uom: r.uom,
        unitPrice: r.unitPrice,
        billable: r.billable,
        note: r.note,
        consumed: r.consumed,
      );

  OrderPhoto _photoFromRow(PhotoRow r) => OrderPhoto(
        uuid: r.uuid,
        serverId: r.serverId,
        kind: r.kind,
        caption: r.caption,
        takenAt: r.takenAt?.toUtc(),
        thumbUrl: r.thumbUrl,
        url: r.url,
        filePath: r.filePath,
        uploadState: UploadState.parse(r.uploadState),
        latitude: r.latitude,
        longitude: r.longitude,
      );

  SignatureInfo _signatureFromRow(SignatureRow r) => SignatureInfo(
        signerName: r.signerName,
        signedAt: r.signedAt?.toUtc(),
        url: r.url,
        filePath: r.filePath,
        uploadState: UploadState.parse(r.uploadState),
      );

  OrderEvent _eventFromRow(EventRow r) => OrderEvent(
        uuid: r.uuid,
        from: r.fromState,
        to: r.toState,
        at: r.at.toUtc(),
        latitude: r.latitude,
        longitude: r.longitude,
        accuracy: r.accuracy,
        source: r.source,
        by: r.by,
        local: r.local,
      );
}
