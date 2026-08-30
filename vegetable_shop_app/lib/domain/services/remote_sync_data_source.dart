/// A remote sync target (Supabase). Abstracted so tests can use a fake and so
/// the sync engine does not depend on the Supabase SDK directly.
///
/// A [RemoteEntity] is a row pulled down from the remote that has a newer
/// `updatedAt` than the local copy — used for Last-Write-Wins resolution.
class RemoteEntity {
  const RemoteEntity({
    required this.entityType,
    required this.payload,
  });

  final String entityType;
  final Map<String, Object?> payload;

  String get id => payload['id'] as String;
  int get updatedAt => (payload['updated_at'] as num?)?.toInt() ?? 0;
}

abstract interface class RemoteSyncDataSource {
  /// Inserts or updates a single entity row on the remote.
  Future<void> upsert(String entityType, Map<String, Object?> payload);

  /// Soft-or-hard deletes a row on the remote.
  Future<void> delete(String entityType, String entityId);

  /// Pulls entities updated at or after [since] for the given types.
  Future<List<RemoteEntity>> pullSince({required int since, required List<String> entityTypes});
}
