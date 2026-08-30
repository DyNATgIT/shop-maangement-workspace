import 'package:shared_preferences/shared_preferences.dart';

/// Persists the high-water mark (`updated_at`) of the last successful pull.
abstract interface class SyncCursorStore {
  Future<int> get();

  Future<void> set(int cursor);
}

class SharedPrefsSyncCursorStore implements SyncCursorStore {
  SharedPrefsSyncCursorStore(this._prefs);
  final SharedPreferences _prefs;

  static const String _key = 'sync_pull_cursor';

  @override
  Future<int> get() async => _prefs.getInt(_key) ?? 0;

  @override
  Future<void> set(int cursor) => _prefs.setInt(_key, cursor);
}
