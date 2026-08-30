import '../entities/outbox_entry.dart';

/// Transactional outbox contract.
///
/// Every local mutation is enqueued here and drained by the sync engine.
abstract interface class OutboxRepository {
  /// Reactive count of entries still needing to reach the remote.
  Stream<int> watchPendingCount();

  Future<int> pendingCount();

  /// Entries that exhausted retries and need user attention.
  Future<int> failedCount();

  Future<void> enqueue({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, Object?> payload,
  });

  Future<List<OutboxEntry>> pending({int limit});

  Future<void> markStarted(int id);

  Future<void> markSynced(int id);

  Future<void> markFailed(int id, String error);

  Future<void> remove(int id);
}
