import 'package:drift/drift.dart' hide Column;
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/repositories/reconcile_repository.dart';
import 'package:vegetable_shop_app/domain/entities/product.dart';
import 'package:vegetable_shop_app/domain/entities/customer.dart';
import 'package:vegetable_shop_app/domain/entities/purchase.dart';
import 'package:vegetable_shop_app/domain/entities/payment.dart';
import 'package:vegetable_shop_app/domain/entities/sale.dart';
import 'package:vegetable_shop_app/domain/entities/stock_adjustment.dart';

/// Applies remote rows to the local Drift DB, respecting Last-Write-Wins.
class DriftReconcileRepository implements ReconcileRepository {
  DriftReconcileRepository(this._db);
  final AppDatabase _db;

  @override
  Future<bool> applyRemote(String entityType, Map<String, Object?> payload) async {
    final int remoteUpdatedAt = (payload['updated_at'] as num?)?.toInt() ?? 0;
    final String id = payload['id'] as String;

    switch (entityType) {
      case 'product':
        return _applyProduct(id, remoteUpdatedAt, payload);
      case 'customer':
        return _applyCustomer(id, remoteUpdatedAt, payload);
      case 'sale':
        return _applySale(id, remoteUpdatedAt, payload);
      case 'purchase':
        return _applyPurchase(id, remoteUpdatedAt, payload);
      case 'payment':
        return _applyPayment(id, remoteUpdatedAt, payload);
      case 'stock_adjustment':
        return _applyStockAdjustment(id, remoteUpdatedAt, payload);
      default:
        return false;
    }
  }

  Future<bool> _isNewer(String table, String id, int remoteUpdatedAt) async {
    final String q = 'SELECT updated_at FROM $table WHERE id = ?';
    final row = await _db.customSelect(q, variables: [Variable<String>(id)]).getSingleOrNull();
    if (row == null) return true; // no local copy → apply
    final int localUpdatedAt = (row.data['updated_at'] as num?)?.toInt() ?? 0;
    return remoteUpdatedAt > localUpdatedAt;
  }

  Future<bool> _applyProduct(String id, int remoteUpdatedAt, Map<String, Object?> p) async {
    if (!await _isNewer('products', id, remoteUpdatedAt)) return false;
    await _db.into(_db.products).insertOnConflictUpdate(Product.fromMap(p).toCompanion());
    return true;
  }

  Future<bool> _applyCustomer(String id, int remoteUpdatedAt, Map<String, Object?> p) async {
    if (!await _isNewer('customers', id, remoteUpdatedAt)) return false;
    await _db.into(_db.customers).insertOnConflictUpdate(Customer.fromMap(p).toCompanion());
    return true;
  }

  Future<bool> _applySale(String id, int remoteUpdatedAt, Map<String, Object?> p) async {
    if (!await _isNewer('sales', id, remoteUpdatedAt)) return false;
    await _db.into(_db.sales).insertOnConflictUpdate(Sale.fromMap(p).toCompanion());
    return true;
  }

  Future<bool> _applyPurchase(String id, int remoteUpdatedAt, Map<String, Object?> p) async {
    if (!await _isNewer('purchases', id, remoteUpdatedAt)) return false;
    await _db.into(_db.purchases).insertOnConflictUpdate(Purchase.fromMap(p).toCompanion());
    return true;
  }

  Future<bool> _applyPayment(String id, int remoteUpdatedAt, Map<String, Object?> p) async {
    if (!await _isNewer('payments', id, remoteUpdatedAt)) return false;
    await _db.into(_db.payments).insertOnConflictUpdate(Payment.fromMap(p).toCompanion());
    return true;
  }

  Future<bool> _applyStockAdjustment(String id, int remoteUpdatedAt, Map<String, Object?> p) async {
    if (!await _isNewer('stock_adjustments', id, remoteUpdatedAt)) return false;
    await _db.into(_db.stockAdjustments).insertOnConflictUpdate(
        StockAdjustment.fromMap(p).toCompanion());
    return true;
  }
}
