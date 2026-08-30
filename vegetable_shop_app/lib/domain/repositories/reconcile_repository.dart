/// Applies a remote entity onto the local database using **Last-Write-Wins**:
/// the remote row is only written if its `updated_at` is newer than the local
/// copy (or the local copy doesn't exist).
abstract interface class ReconcileRepository {
  /// Returns `true` if the remote row was applied locally.
  Future<bool> applyRemote(String entityType, Map<String, Object?> payload);
}
