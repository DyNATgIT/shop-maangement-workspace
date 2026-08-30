import 'package:vegetable_shop_app/core/database/app_database.dart' hide ShopSettings;
import 'package:vegetable_shop_app/core/utils/id_generator.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/shop_settings.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);
  final AppDatabase _db;

  @override
  Future<ShopSettings> get() async {
    final row = await (_db.select(_db.shopSettings)..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (row != null) return row.toDomain();
    final defaultSettings = ShopSettings(updatedAt: nowMillis());
    await save(defaultSettings);
    return defaultSettings;
  }

  @override
  Stream<ShopSettings> watch() =>
      (_db.select(_db.shopSettings)..where((t) => t.id.equals(1)))
          .watchSingleOrNull()
          .map((row) => row?.toDomain() ?? ShopSettings(updatedAt: nowMillis()));

  @override
  Future<void> save(ShopSettings settings) =>
      _db.into(_db.shopSettings).insertOnConflictUpdate(settings.toCompanion());

  /// Atomically allocates the next sequential bill number and persists it.
  @override
  Future<String> nextBillNumber() {
    return _db.transaction(() async {
      final row =
          await (_db.select(_db.shopSettings)..where((t) => t.id.equals(1))).getSingleOrNull();
      final int next = (row?.lastBillNumber ?? 0) + 1;
      await (_db.update(_db.shopSettings)..where((t) => t.id.equals(1))).write(
        ShopSettingsCompanion(
          lastBillNumber: Value(next),
          updatedAt: Value(nowMillis()),
        ),
      );
      return next.toString().padLeft(6, '0');
    });
  }
}
