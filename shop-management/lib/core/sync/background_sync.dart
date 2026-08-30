import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // This will be called periodically in background
      // TODO: Call SyncService.syncPendingChanges()
      return true;
    } catch (e) {
      return false;
    }
  });
}

class BackgroundSync {
  static Future<void> register() async {
    await Workmanager().registerPeriodicTask(
      "syncTask",
      "syncPendingChanges",
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }
}
