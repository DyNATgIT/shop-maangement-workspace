import 'package:drift/drift.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/core/utils/id_generator.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/customer.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';

class DriftCustomerRepository implements CustomerRepository {
  DriftCustomerRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Customer>> watchActive() =>
      (_db.select(_db.customers)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm(expression: t.name)]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<List<Customer>> getActive() async =>
      (_db.select(_db.customers)..where((t) => t.deleted.equals(false)))
          .get()
          .then((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<Customer?> getById(String id) async =>
      (_db.select(_db.customers)..where((t) => t.id.equals(id)))
          .getSingleOrNull()
          .then((r) => r?.toDomain());

  @override
  Future<void> save(Customer customer) =>
      _db.into(_db.customers).insertOnConflictUpdate(customer.toCompanion());

  @override
  Future<void> delete(String id) async {
    final now = nowMillis();
    await (_db.update(_db.customers)..where((t) => t.id.equals(id))).write(
      CustomersCompanion(
        deleted: const Value(true),
        updatedAt: Value(now),
        isActive: const Value(false),
      ),
    );
  }

  @override
  Future<double> totalDue() async {
    final double opening = await _rawSum(
        "SELECT COALESCE(SUM(opening_balance), 0) FROM customers WHERE deleted = 0");
    final double credit = await _rawSum(
        "SELECT COALESCE(SUM(total), 0) FROM sales WHERE deleted = 0 AND payment_mode = 'credit'");
    final double paid = await _rawSum(
        "SELECT COALESCE(SUM(amount), 0) FROM payments WHERE deleted = 0");
    return opening + credit - paid;
  }

  Future<double> _rawSum(String sql) async {
    final QueryRow row = await _db.customSelect(sql).getSingle();
    final Object? value = row.data.values.first;
    return (value as num?)?.toDouble() ?? 0;
  }
}
