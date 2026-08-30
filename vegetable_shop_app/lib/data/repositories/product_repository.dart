import 'package:drift/drift.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/core/utils/id_generator.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/product.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';

class DriftProductRepository implements ProductRepository {
  DriftProductRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Product>> watchActive() =>
      (_db.select(_db.products)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<List<Product>> getActive() async =>
      (_db.select(_db.products)..where((t) => t.deleted.equals(false)))
          .get()
          .then((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<Product?> getById(String id) async {
    final row = await (_db.select(_db.products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row?.toDomain();
  }

  @override
  Future<void> save(Product product) {
    final products = _db.products;
    return _db.into(products).insertOnConflictUpdate(product.toCompanion());
  }

  @override
  Future<void> adjustStock(String id, double delta) async {
    await _db.customUpdate(
      'UPDATE products SET stock_qty = stock_qty + ?, updated_at = ? WHERE id = ?',
      variables: <Variable>[
        Variable<double>(delta),
        Variable<int>(nowMillis()),
        Variable<String>(id),
      ],
      updates: {_db.products},
    );
  }

  @override
  Future<void> delete(String id) async {
    final now = nowMillis();
    await (_db.update(_db.products)..where((t) => t.id.equals(id))).write(
      ProductsCompanion(
        deleted: const Value(true),
        updatedAt: Value(now),
        isActive: const Value(false),
      ),
    );
    // Queue the delete for sync via the outbox (implemented in sync layer).
  }

  @override
  Future<List<Product>> lowStock() async {
    return (_db.select(_db.products)
          ..where(
            (t) =>
                t.deleted.equals(false) &
                t.isActive.equals(true) &
                t.stockQty.isSmallerOrEqual(t.lowStockThreshold),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.stockQty)]))
        .get()
        .then((rows) => rows.map((r) => r.toDomain()).toList());
  }
}
