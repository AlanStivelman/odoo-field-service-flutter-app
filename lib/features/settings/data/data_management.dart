import '../../../core/db/app_database.dart';
import '../../../core/services/attachment_store.dart';
import '../../sync/data/outbox_repository.dart';

/// "Clear local data": removes the database and the stored attachments.
class DataManagement {
  DataManagement({required this.db, required this.outbox, required this.attachments});

  final AppDatabase db;
  final OutboxRepository outbox;
  final AttachmentStore attachments;

  /// Number of changes that have not reached the server.
  Future<int> unsyncedCount() => outbox.unresolvedCount();

  /// Clears everything. Refuses (returns false) while operations are waiting, unless [force].
  Future<bool> clearLocalData({bool force = false}) async {
    if (!force && await unsyncedCount() > 0) return false;
    await db.clearAll();
    await attachments.deleteAll();
    return true;
  }
}
