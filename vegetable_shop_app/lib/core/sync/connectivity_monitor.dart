import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstracts network reachability so the scheduler and tests don't depend on
/// the platform connectivity plugin directly.
abstract interface class ConnectivityMonitor {
  Stream<bool> get onStatus;

  Future<bool> get isOnline;
}

class ConnectivityPlusMonitor implements ConnectivityMonitor {
  final Connectivity _connectivity = Connectivity();

  @override
  Stream<bool> get onStatus =>
      _connectivity.onConnectivityChanged.map((results) => _anyOnline(results));

  @override
  Future<bool> get isOnline async =>
      _anyOnline(await _connectivity.checkConnectivity());

  static bool _anyOnline(List<ConnectivityResult> results) => results.any(
        (r) => r != ConnectivityResult.none,
      );
}
