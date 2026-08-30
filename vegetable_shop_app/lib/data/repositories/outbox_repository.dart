import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/core/utils/id_generator.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/outbox_entry.dart';
import 'package:vegetable_shop_app/domain/repositories/outbox_repository.dart';

class DriftOutboxRepository implements OutboxRepository {
  DriftOutboxRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<int> watchPendingCount() =>
      (_db.select(_db.syncOutbox)..where((t) => t.status.isNotIn(<String>['synced'])))
          .watch()
          .map((rows) => rows.length);

  @override
  Future<int> pendingCount() async =>
      (_db.select(_db.syncOutbox)..where((t) => t.status.isNotIn(<String>['synced'])))
          .get()
          .then((rows) => rows.length);

  @override
  Future<int> failedCount() async =>
      (_db.select(_db.syncOutbox)..where((t) => t.status.equals('failed')))
          .get()
          .then((rows) => rows.length);

  @override
  Future<void> enqueue({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, Object?> payload,
  }) async {
    await _db.into(_db.syncOutbox).insert(SyncOutboxCompanion.insert(
          entityType: entityType,
          entityId: entityId,
          operation: operation,
          payload: jsonEncode(payload),
        ));
  }

  @override
  Future<List<OutboxEntry>> pending({int limit = 50}) async {
    final rows = await (_db.select(_db.syncOutbox)
          ..where((t) => t.status.isNotIn(<String>['synced']))
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(limit))
        .get();
    return rows.map((r) => r.toDomain()).toList();
  }

  @override
  Future<void> markStarted(int id) async {
    await (_db.update(_db.syncOutbox)..where((t) => t.id.equals(id))).write(
      SyncOutboxCompanion(
        status: const Value('syncing'),
        updatedAt: Value(nowMillis()),
      ),
    );
  }

  @override
  Future<void> markSynced(int id) async {
    final now = nowMillis();
    await (_db.update(_db.syncOutbox)..where((t) => t.id.equals(id))).write(
      SyncOutboxCompanion(
        status: const Value('synced'),
        syncedAt: Value(now),
        updatedAt: Value(now),
        lastError: const Value(null),
      ),
    );
  }

  @override
  Future<void> markFailed(int id, String error) async {
    // Atomic: bump attempts and set status in a single statement.
    await _db.customUpdate(
      'UPDATE sync_outbox SET status = ?, attempts = attempts + 1, '
      'last_error = ?, updated_at = ? WHERE id = ?',
      variables: <Variable>[
        Variable<String>('failed'),
        Variable<String>(error),
        Variable<int>(nowMillis()),
        Variable<int>(id),
      ],
      updates: {_db.syncOutbox},
    );
  }

  @override
  Future<void> remove(int id) async {
    await (_db.delete(_db.syncOutbox)..where((t) => t.id.equals(id))).go();
  }
}
