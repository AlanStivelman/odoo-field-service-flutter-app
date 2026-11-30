import 'dart:convert';

import '../../../core/db/app_database.dart';
import '../../../core/utils/json_utils.dart';

enum OutboxStatus {
  pending,
  sending,
  applied,
  rejected,
  conflict;

  static OutboxStatus parse(String s) => values.firstWhere((e) => e.name == s, orElse: () => pending);

  /// Still waiting for the server to apply it (pending or in flight).
  bool get isInFlight => this == pending || this == sending;

  /// Needs the technician's attention.
  bool get isIssue => this == rejected || this == conflict;
}

/// Operation types of API.md section 3.
class OpType {
  const OpType._();
  static const transition = 'transition';
  static const claim = 'claim';
  static const decline = 'decline';
  static const materialSet = 'material_set';
  static const photoAdd = 'photo_add';
  static const signatureSet = 'signature_set';
  static const notesSet = 'notes_set';
  static const checklistSet = 'checklist_set';
  static const orderCreate = 'order_create';
  static const invoice = 'invoice';
}

/// An operation waiting in (or resolved by) the outbox.
class OutboxOp {
  const OutboxOp({
    required this.seq,
    required this.uuid,
    required this.type,
    required this.orderId,
    required this.payload,
    required this.deviceTime,
    required this.status,
    required this.attempts,
    required this.lastError,
    required this.lastCode,
    required this.createdAt,
    required this.nextAttemptAt,
  });

  final int seq;
  final String uuid;
  final String type;
  final int? orderId;
  final Map<String, dynamic> payload;
  final DateTime deviceTime;
  final OutboxStatus status;
  final int attempts;
  final String? lastError;
  final String? lastCode;
  final DateTime createdAt;
  final DateTime? nextAttemptAt;

  factory OutboxOp.fromRow(OutboxRow r) => OutboxOp(
        seq: r.seq,
        uuid: r.uuid,
        type: r.type,
        orderId: r.orderId,
        payload: asMap(_decode(r.payload)),
        deviceTime: r.deviceTime.toUtc(),
        status: OutboxStatus.parse(r.status),
        attempts: r.attempts,
        lastError: r.lastError,
        lastCode: r.lastCode,
        createdAt: r.createdAt.toUtc(),
        nextAttemptAt: r.nextAttemptAt?.toUtc(),
      );

  static Object? _decode(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }
}
