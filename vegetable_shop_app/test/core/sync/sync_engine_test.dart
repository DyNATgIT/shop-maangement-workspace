import 'package:flutter_test/flutter_test.dart';
import 'package:vegetable_shop_app/core/sync/sync_engine.dart';
import 'package:vegetable_shop_app/domain/services/remote_sync_data_source.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeOutboxRepository outbox;
  late FakeRemoteSyncDataSource remote;
  late FakeReconcileRepository reconcile;
  late FakeCursorStore cursor;
  late SyncEngine engine;

  setUp(() {
    outbox = FakeOutboxRepository();
    remote = FakeRemoteSyncDataSource();
    reconcile = FakeReconcileRepository();
    cursor = FakeCursorStore();
    engine = SyncEngine(
      outbox: outbox,
      remote: remote,
      reconcile: reconcile,
      cursor: cursor,
      maxAttempts: 5,
    );
  });

  test('pushes all pending outbox entries and marks them synced', () async {
    await outbox.enqueue(entityType: 'product', entityId: 'p1', operation: 'upsert', payload: {'id': 'p1', 'updated_at': 1});
    await outbox.enqueue(entityType: 'product', entityId: 'p2', operation: 'upsert', payload: {'id': 'p2', 'updated_at': 2});

    final summary = await engine.syncNow();

    expect(remote.upserted, hasLength(2));
    expect(outbox.entries.every((e) => e.status == 'synced'), isTrue);
    expect(summary.pushed, 2);
  });

  test('deletes propagate as delete operations', () async {
    await outbox.enqueue(
        entityType: 'product', entityId: 'p1', operation: 'delete', payload: {'id': 'p1'});

    final summary = await engine.syncNow();

    expect(remote.deleted, hasLength(1));
    expect(remote.deleted.single.$1, 'product');
    expect(remote.deleted.single.$2, 'p1');
    expect(summary.pushed, 1);
  });

  test('network failure records the error and increments attempts without crashing', () async {
    remote.failTimes(1);
    await outbox.enqueue(
        entityType: 'product', entityId: 'p1', operation: 'upsert', payload: {'id': 'p1'});

    final summary = await engine.syncNow();

    expect(outbox.entries.single.status, 'failed');
    expect(outbox.entries.single.attempts, 1);
    expect(summary.pushed, 0);
    expect(summary.failed, 1);
  });

  test('a subsequent sync retries and succeeds after the network recovers', () async {
    remote.failTimes(1);
    await outbox.enqueue(
        entityType: 'product', entityId: 'p1', operation: 'upsert', payload: {'id': 'p1'});

    await engine.syncNow();
    final summary = await engine.syncNow();

    expect(outbox.entries.single.status, 'synced');
    expect(remote.upserted, hasLength(1));
    expect(summary.pushed, 1);
  });

  test('skips a run if it is already in progress', () async {
    final first = engine.syncNow();
    final second = await engine.syncNow();
    await first;

    expect(second.skipped, isTrue);
  });

  test('pull applies remote rows and advances the cursor', () async {
    cursor.value = 100;
    remote.seedRemote(<RemoteEntity>[
      RemoteEntity(entityType: 'product', payload: {'id': 'dev', 'updated_at': 110}),
    ]);

    final summary = await engine.syncNow();

    expect(reconcile.applied, contains('product'));
    expect(cursor.value, 110);
    expect(summary.pulled, greaterThanOrEqualTo(0));
  });
}
