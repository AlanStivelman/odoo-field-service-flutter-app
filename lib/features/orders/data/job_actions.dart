import 'dart:typed_data';

import '../../../core/services/attachment_store.dart';
import '../../../core/services/image_compressor.dart';
import '../../../core/services/location_service.dart';
import '../../materials/models/product.dart';
import '../../session/models/remote_config.dart';
import '../../tracking/domain/tracking_policy.dart';
import '../domain/state_machine.dart';
import '../models/order.dart';
import '../models/order_state.dart';
import 'order_repository.dart';

/// Thrown when a pause is requested without the data the reason needs.
class PauseReasonException implements Exception {
  PauseReasonException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The technician's actions (use cases). Widgets call these; they capture GPS and the device time, write to the
/// local database and the outbox through [OrderRepository], and ask the sync engine to run.
class JobActions {
  JobActions({
    required this.orders,
    required this.location,
    required this.attachments,
    required this.config,
    required this.requestSync,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final OrderRepository orders;
  final LocationSource location;
  final AttachmentStore attachments;
  final RemoteConfig Function() config;
  final void Function() requestSync;
  final DateTime Function() _clock;

  // ------------------------------------------------------------------ state changes

  /// Executes the one-tap action of the order. `complete` is not handled here: it needs the completion screen.
  Future<void> perform(Order order, JobAction action, {HoldReason? reason, String? note, String source = 'manual'}) async {
    switch (action) {
      case JobAction.pause:
        await pause(order.id, reason: reason, note: note);
      case JobAction.complete:
        await complete(order);
      default:
        await moveTo(order.id, OrderStateMachine.targetOf(action), source: source, note: note);
    }
  }

  Future<void> moveTo(int orderId, OrderState to, {String source = 'manual', int? reasonId, String? note, Fix? fix}) async {
    final f = fix ?? await location.currentFix();
    await orders.transition(
      orderId,
      to,
      fix: f,
      source: source,
      reasonId: reasonId,
      note: note,
      allowRelease: config().features.allowRelease,
      at: _clock(),
    );
    requestSync();
  }

  /// Pauses the work. A reason from `config.hold_reasons` is required when the server has any; some reasons also need a note.
  Future<void> pause(int orderId, {HoldReason? reason, String? note}) async {
    final reasons = config().holdReasons;
    if (reasons.isNotEmpty && reason == null) throw PauseReasonException('reason');
    if (reason != null && reason.requiresNote && (note == null || note.trim().isEmpty)) throw PauseReasonException('note');
    await moveTo(orderId, OrderState.onHold, reasonId: reason?.id, note: note);
  }

  Future<void> complete(Order order) async {
    final missing = OrderStateMachine.missingForCompletion(order, features: config().features);
    final fix = await location.currentFix();
    await orders.transition(
      order.id,
      OrderState.completed,
      fix: fix,
      missing: missing,
      allowRelease: config().features.allowRelease,
      at: _clock(),
    );
    requestSync();
  }

  /// Hands the job back (only when `features.allow_decline`).
  Future<void> release(Order order, {String? reason}) async {
    if (order.state == OrderState.assigned) {
      await orders.decline(order.id, reason: reason);
    } else {
      await moveTo(order.id, OrderState.assigned, note: reason);
    }
    requestSync();
  }

  Future<void> claim(Order order) async {
    final fix = await location.currentFix();
    await orders.claim(order.id, fix: fix);
    requestSync();
  }

  // ------------------------------------------------------------------ field data

  Future<void> saveNotes(int orderId, {String? technicianNotes, String? customerFeedback}) async {
    await orders.setNotes(orderId, technicianNotes: technicianNotes, customerFeedback: customerFeedback);
    requestSync();
  }

  Future<void> toggleChecklist(int orderId, ChecklistItem item, bool done) async {
    await orders.setChecklistItem(orderId, item.id, done: done);
    requestSync();
  }

  Future<void> saveMaterial(int orderId, OrderMaterial line) async {
    await orders.setMaterial(orderId, line, sendPrice: config().features.allowEditPrice);
    requestSync();
  }

  Future<void> removeMaterial(int orderId, OrderMaterial line) async {
    await orders.removeMaterial(orderId, line);
    requestSync();
  }

  /// Compresses the picture, stores it and queues the upload.
  Future<String> addPhoto(int orderId, Uint8List bytes, {required String kind, String caption = ''}) async {
    final sync = config().sync;
    final jpeg = await ImageCompressor.compress(bytes, maxPx: sync.photoMaxPx, quality: sync.photoQuality);
    final path = await attachments.savePhoto(jpeg);
    final fix = await location.currentFix(timeout: const Duration(seconds: 2));
    final id = await orders.addPhoto(orderId, filePath: path, kind: kind, caption: caption, fix: fix);
    requestSync();
    return id;
  }

  Future<void> saveSignature(int orderId, {required String signerName, required Uint8List png}) async {
    final path = await attachments.saveSignature(png);
    final fix = await location.currentFix(timeout: const Duration(seconds: 2));
    await orders.setSignature(orderId, signerName: signerName, filePath: path, fix: fix);
    requestSync();
  }

  Future<void> invoice(int orderId, String action, {String? email, String? message}) async {
    await orders.queueInvoice(orderId, action, email: email, message: message);
    requestSync();
  }

  // ------------------------------------------------------------------ materials helpers

  /// Builds the material line for a catalog product.
  OrderMaterial lineFor(Product product, {double qty = 1, required String uuid, bool? billable}) => OrderMaterial(
        uuid: uuid,
        productId: product.id,
        name: product.name,
        defaultCode: product.defaultCode,
        barcode: product.barcode,
        qty: qty,
        uom: product.uom,
        unitPrice: product.price,
        billable: billable ?? product.billableDefault,
      );
}
