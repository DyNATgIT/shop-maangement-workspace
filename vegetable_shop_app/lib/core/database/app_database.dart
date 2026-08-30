import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../utils/id_generator.dart';
import 'tables.dart';

export 'tables.dart';
export 'package:drift/drift.dart' show Value;

part 'app_database.g.dart';

/// The local offline-first database (Drift/SQLite).
///
/// Use [AppDatabase.open] in production and [AppDatabase.memory] in tests so
/// no real on-disk file is created.
@DriftDatabase(
  tables: <Type>[
    Products,
    Customers,
    Sales,
    SaleItems,
    Purchases,
    Payments,
    StockAdjustments,
    ShopSettings,
    SyncOutbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Injected [QueryExecutor] (file-based or in-memory).
  AppDatabase(super.e);

  /// Production database file in the app documents directory.
  factory AppDatabase.open() {
    return AppDatabase(_openConnection());
  }

  /// In-memory database for tests.
  factory AppDatabase.memory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  /// Ensures the single settings row exists and turns on FK enforcement.
  Future<void> ensureUserSchema() async {
    await customStatement('PRAGMA foreign_keys = ON');
    final int count =
        await (select(shopSettings)).get().then((rows) => rows.length);
    if (count == 0) {
      await into(shopSettings).insert(const ShopSettingsCompanion(id: Value(1)));
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dir.path, 'vegetable_shop.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
