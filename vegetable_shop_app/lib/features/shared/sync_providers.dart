import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_components.dart';

/// Reactive pending-sync count (0 = fully synced).
final pendingSyncCountProvider = StreamProvider<int>(
  (ref) => ref.watch(outboxRepositoryProvider).watchPendingCount(),
);

/// Whether the background sync worker is currently running a cycle.
final isSyncingProvider = Provider<bool>(
  (ref) => ref.watch(backgroundSyncProvider).isSyncing,
);

/// Convenience: the current [SyncState].
final syncStateProvider = Provider<SyncState>((ref) {
  final AsyncValue<int> pending = ref.watch(pendingSyncCountProvider);
  final bool syncing = ref.watch(isSyncingProvider);
  if (syncing) return SyncState.syncing;
  if (!pending.hasValue) return SyncState.synced;
  if (pending.value == 0) return SyncState.synced;
  return SyncState.pending;
});
