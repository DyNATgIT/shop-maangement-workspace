import 'package:drift/drift.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/core/utils/id_generator.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/purchase.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';

class DriftPurchaseRepository implements PurchaseRepository {
  DriftPurchaseRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Purchase>> watchRecent() =>
      (_db.select(_db.purchases)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.purchaseDate)]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<List<Purchase>> getByDay(DateTime day) async {
    final DateTime start = DateTime(day.year, day.month, day.day);
    final DateTime end = start.add(const Duration(days: 1));
    return (_db.select(_db.purchases)
          ..where((t) =>
              t.deleted.equals(false) &
              t.purchaseDate.isBetweenValues(
                  start.millisecondsSinceEpoch, end.millisecondsSinceEpoch))
          ..orderBy([(t) => OrderingTerm.desc(t.purchaseDate)]))
        .get()
        .then((rows) => rows.map((r) => r.toDomain()).toList());
  }

  @override
  Future<void> save(Purchase purchase) {
    // A purchase increases the product's stock.
    return _db.transaction(() async {
      // 1) Save the purchase record.
      await _db.into(_db.purchases).insertOnConflictUpdate(purchase.toCompanion());
      // 2) Bump the linked product's stock (if it points to an existing product).
      final pid = purchase.productId;
      if (pid != null) {
        // Convert purchase qty to base unit when possible. Since a purchase may
        // be in "g" while product tracks "kg", normalise to product's unit.
        final product = await (_db.select(_db.products)
              ..where((t) => t.id.equals(pid)))
            .getSingleOrNull();
        if (product != null) {
          final double delta = purchase.unit == 'g' ? purchase.qty / 1000 : purchase.qty;
          final double newStock = product.stockQty + delta;
          await (_db.update(_db.products)..where((t) => t.id.equals(pid))).write(
            ProductsCompanion(
              stockQty: Value(newStock),
              updatedAt: Value(nowMillis()),
            ),
          );
        }
      }
    });
  }
}
