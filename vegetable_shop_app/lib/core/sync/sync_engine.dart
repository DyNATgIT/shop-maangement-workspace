// ignore_for_file: prefer_initializing_formals

import 'dart:convert';

import 'package:vegetable_shop_app/domain/repositories/outbox_repository.dart';
import 'package:vegetable_shop_app/domain/repositories/reconcile_repository.dart';
import 'package:vegetable_shop_app/domain/services/remote_sync_data_source.dart';

import 'sync_cursor_store.dart';

/// Result of a sync run.
class SyncSummary {
  const SyncSummary({
    this.skipped = false,
    this.pushed = 0,
    this.failed = 0,
    this.pulled = 0,
  });

  /// `true` if a sync was already in progress, so this run was skipped.
  final bool skipped;
  final int pushed;
  final int failed;
  final int pulled;

  static const SyncSummary none = SyncSummary();
}

/// Orchestrates offline-first synchronisation.
///
/// * **Push**: drains the outbox, upserting/deleting rows on the remote.
/// * **Pull**: fetches remote rows newer than the stored cursor and applies
///   them locally with Last-Write-Wins (via [ReconcileRepository]).
class SyncEngine {
  SyncEngine({
    required OutboxRepository outbox,
    required RemoteSyncDataSource remote,
    required ReconcileRepository reconcile,
    required SyncCursorStore cursor,
    this.maxAttempts = 5,
  })  : _outbox = outbox,
        _remote = remote,
        _reconcile = reconcile,
        _cursor = cursor;

  final OutboxRepository _outbox;
  final RemoteSyncDataSource _remote;
  final ReconcileRepository _reconcile;
  final SyncCursorStore _cursor;
  final int maxAttempts;

  bool _running = false;

  static const List<String> _types = <String>[
    'product',
    'customer',
    'sale',
    'purchase',
    'payment',
    'stock_adjustment',
  ];

  bool get isRunning => _running;

  /// Runs a full sync cycle (push then pull). Re-entrant-safe.
  Future<SyncSummary> syncNow() async {
    if (_running) return SyncSummary(skipped: true);
    _running = true;
    try {
      final int pushed = await _push();
      final int failed = await _outbox.failedCount();
      final int pulled = await _pull();
      return SyncSummary(pushed: pushed, failed: failed, pulled: pulled);
    } finally {
      _running = false;
    }
  }

  Future<int> _push() async {
    final entries = await _outbox.pending();
    int pushed = 0;
    for (final e in entries) {
      if (e.attempts >= maxAttempts) continue;
      await _outbox.markStarted(e.id);
      try {
        if (e.operation == 'delete') {
          await _remote.delete(e.entityType, e.entityId);
        } else {
          await _remote.upsert(e.entityType, _decode(e.payload));
        }
        await _outbox.markSynced(e.id);
        pushed++;
      } on Object catch (err) {
        await _outbox.markFailed(e.id, err.toString());
      }
    }
    return pushed;
  }

  Future<int> _pull() async {
    final int since = await _cursor.get();
    final List<RemoteEntity> remote = await _remote.pullSince(
      since: since,
      entityTypes: _types,
    );
    int applied = 0;
    int maxUpdated = since;
    for (final entity in remote) {
      final bool didApply = await _reconcile.applyRemote(entity.entityType, entity.payload);
      if (didApply) applied++;
      if (entity.updatedAt > maxUpdated) maxUpdated = entity.updatedAt;
    }
    if (maxUpdated > since) await _cursor.set(maxUpdated);
    return applied;
  }

  Map<String, Object?> _decode(String payload) =>
      (jsonDecode(payload) as Map<String, Object?>);
}
