import 'package:exp_money/features/sync/domain/entities/sync_summary.dart';

/// Contract for synchronizing local SQLite records with Cloud Firestore.
abstract interface class SyncRepository {
  Future<SyncSummary> syncNow(String userId);

  Future<DateTime?> getLastSyncTime(String userId);

  Future<void> clearSyncedUserData(String userId);
}
