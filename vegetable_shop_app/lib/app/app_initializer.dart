import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import '../core/database/app_database.dart';
import '../core/init/data_seeder.dart';
import 'providers.dart';

/// Wires up all long-lived dependencies before the UI mounts.
class AppInitializer {
  AppInitializer._();

  static Future<void> initialize(ProviderContainer container) async {
    // Offline database.
    final AppDatabase db = container.read(appDatabaseProvider);
    await db.ensureUserSchema();
    await DataSeeder.seedIfEmpty(db);

    // Best-effort cloud sync (only when configured).
    if (AppConfig.syncConfigured) {
      try {
        await Supabase.initialize(
          url: AppConfig.supabaseUrl,
          publishableKey: AppConfig.supabaseAnonKey,
        );
      } on Object catch (e) {
        // Sync is best-effort; the app must still work fully offline.
        assert(() {
          // ignore: avoid_print
          print('Supabase init failed: $e');
          return true;
        }());
      }
    }
  }
}
