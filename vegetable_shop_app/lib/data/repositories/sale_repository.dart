import 'package:drift/drift.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/core/utils/id_generator.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/sale.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';

/// Compute the start/end-of-day bounds for a [DateTime]'s date.
(int start, int end) _dayBounds(DateTime day) {
  final DateTime start = DateTime(day.year, day.month, day.day);
  final DateTime end = start.add(const Duration(days: 1));
  return (start.millisecondsSinceEpoch, end.millisecondsSinceEpoch);
}

class DriftSaleRepository implements SaleRepository {
  DriftSaleRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Sale>> watchRecent({int limit = 20}) =>
      (_db.select(_db.sales)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<List<Sale>> getRecent({int limit = 20}) async =>
      (_db.select(_db.sales)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .get()
          .then((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<List<SaleItem>> getItems(String saleId) async =>
      (_db.select(_db.saleItems)..where((t) => t.saleId.equals(saleId)))
          .get()
          .then((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<Sale?> getBillDetail(String id) async {
    final row =
        await (_db.select(_db.sales)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final items = await getItems(id);
    return row.toDomain(items: items);
  }

  @override
  Future<List<Sale>> getByDay(DateTime day) async {
    final (start, end) = _dayBounds(day);
    return (_db.select(_db.sales)
          ..where((t) => t.deleted.equals(false) & t.createdAt.isBetweenValues(start, end))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get()
        .then((rows) => rows.map((r) => r.toDomain()).toList());
  }

  @override
  Future<double> todayTotal(DateTime day) async {
    final (start, end) = _dayBounds(day);
    final sumExp = _db.sales.total.sum();
    final query = _db.selectOnly(_db.sales)
      ..addColumns([sumExp])
      ..where(_db.sales.deleted.equals(false) &
          _db.sales.createdAt.isBetweenValues(start, end));
    final row = await query.getSingle();
    return row.read(sumExp)?.toDouble() ?? 0;
  }

  @override
  Future<int> todayCount(DateTime day) async {
    final (start, end) = _dayBounds(day);
    final countExp = _db.sales.id.count();
    final query = _db.selectOnly(_db.sales)
      ..addColumns([countExp])
      ..where(_db.sales.deleted.equals(false) &
          _db.sales.createdAt.isBetweenValues(start, end));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  @override
  Future<void> saveSale(Sale sale) async {
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.sales)..where((t) => t.id.equals(sale.id))).getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.sales).insert(sale.toCompanion());
        for (final item in sale.items) {
          await _db.into(_db.saleItems).insert(item.toCompanion(sale.id));
        }
      } else {
        await (_db.update(_db.sales)..where((t) => t.id.equals(sale.id)))
            .write(sale.toCompanion());
        // Replace items.
        await (_db.delete(_db.saleItems)..where((t) => t.saleId.equals(sale.id))).go();
        for (final item in sale.items) {
          await _db.into(_db.saleItems).insert(item.toCompanion(sale.id));
        }
      }
    });
  }

  @override
  Future<void> deleteSale(String id) async {
    await _db.transaction(() async {
      final now = nowMillis();
      await (_db.update(_db.sales)..where((t) => t.id.equals(id))).write(
        SalesCompanion(
          deleted: const Value(true),
          updatedAt: Value(now),
        ),
      );
    });
  }
}
