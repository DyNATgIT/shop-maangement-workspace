import 'package:drift/drift.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/core/utils/id_generator.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/stock_adjustment.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';

class DriftStockRepository implements StockRepository {
  DriftStockRepository(this._db);
  final AppDatabase _db;

  @override
  Future<void> adjust(StockAdjustment adjustment, {required String productId}) {
    return _db.transaction(() async {
      // 1) Record the adjustment.
      await _db.into(_db.stockAdjustments).insert(adjustment.toCompanion());

      // 2) Atomically apply the signed delta to the product's stock.
      await _db.customUpdate(
        'UPDATE products SET stock_qty = stock_qty + ?, updated_at = ? WHERE id = ?',
        variables: <Variable>[
          Variable<double>(adjustment.qtyDelta),
          Variable<int>(nowMillis()),
          Variable<String>(productId),
        ],
        updates: {_db.products},
      );
    });
  }
}
