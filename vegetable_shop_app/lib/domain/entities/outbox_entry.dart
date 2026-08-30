/// A row in the transactional outbox waiting to be pushed to the remote.
class OutboxEntry {
  const OutboxEntry({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.status,
    required this.attempts,
    required this.createdAt,
    required this.updatedAt,
    this.syncedAt,
    this.lastError,
  });

  final int id;
  final String entityType;
  final String entityId;
  final String operation; // upsert | delete
  final String payload;
  final String status; // pending | syncing | synced | failed
  final int attempts;
  final int createdAt;
  final int updatedAt;
  final int? syncedAt;
  final String? lastError;

  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';
  bool get isSynced => status == 'synced';

  OutboxEntry copyWith({
    String? status,
    int? attempts,
    int? updatedAt,
    int? syncedAt,
    String? lastError,
  }) =>
      OutboxEntry(
        id: id,
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: payload,
        status: status ?? this.status,
        attempts: attempts ?? this.attempts,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt ?? this.syncedAt,
        lastError: lastError ?? this.lastError,
      );

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'entity_type': entityType,
        'entity_id': entityId,
        'operation': operation,
        'payload': payload,
        'status': status,
        'attempts': attempts,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'synced_at': syncedAt,
        'last_error': lastError,
      };

  factory OutboxEntry.fromMap(Map<String, Object?> map) => OutboxEntry(
        id: (map['id'] as num).toInt(),
        entityType: map['entity_type'] as String,
        entityId: map['entity_id'] as String,
        operation: map['operation'] as String,
        payload: map['payload'] as String,
        status: (map['status'] as String?) ?? 'pending',
        attempts: (map['attempts'] as num?)?.toInt() ?? 0,
        createdAt: (map['created_at'] as num).toInt(),
        updatedAt: (map['updated_at'] as num).toInt(),
        syncedAt: (map['synced_at'] as num?)?.toInt(),
        lastError: map['last_error'] as String?,
      );
}
