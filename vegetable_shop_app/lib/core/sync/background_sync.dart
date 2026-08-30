// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:vegetable_shop_app/core/constants/app_constants.dart';

import 'connectivity_monitor.dart';
import 'sync_engine.dart';

/// Fully automatic background sync.
///
/// Triggers a [SyncEngine.syncNow] when:
///  * app start ([start]),
///  * connectivity is regained,
///  * a write happens ([trigger], debounced),
///  * the periodic timer fires.
class BackgroundSync {
  BackgroundSync({
    required SyncEngine engine,
    required ConnectivityMonitor connectivity,
    this.interval = AppConstants.syncInterval,
    this.debounce = const Duration(seconds: 3),
  })  : _engine = engine,
        _connectivity = connectivity;

  final SyncEngine _engine;
  final ConnectivityMonitor _connectivity;
  final Duration interval;
  final Duration debounce;

  Timer? _timer;
  StreamSubscription<bool>? _connSub;
  Timer? _debounceTimer;

  /// Last sync summary for the UI.
  SyncSummary lastSummary = SyncSummary.none;
  bool get isSyncing => _engine.isRunning;

  Future<void> start() async {
    // Periodic health check.
    _timer = Timer.periodic(interval, (_) => run());
    // React to connectivity regained.
    _connSub = _connectivity.onStatus.listen((online) {
      if (online) run();
    });
    // Initial sync on launch.
    await run();
  }

  /// Debounced trigger, e.g. after a billing write.
  void trigger() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => run());
  }

  Future<void> run() async {
    if (!await _connectivity.isOnline) return;
    lastSummary = await _engine.syncNow();
  }

  Future<void> dispose() async {
    _timer?.cancel();
    _connSub?.cancel();
    _debounceTimer?.cancel();
  }
}
