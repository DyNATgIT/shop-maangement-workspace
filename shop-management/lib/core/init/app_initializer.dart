import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/drift/database.dart';
import '../providers/database_provider.dart';

class AppInitializer {
  static Future<void> initialize(ProviderContainer container) async {
    // Initialize database
    final db = container.read(databaseProvider);
    await db.customSelect('SELECT 1').get(); // Test connection
  }
}
