import 'package:drift/drift.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/data/mappers/entity_mappers.dart';
import 'package:vegetable_shop_app/domain/entities/payment.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';

class DriftPaymentRepository implements PaymentRepository {
  DriftPaymentRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Payment>> watchRecent() =>
      (_db.select(_db.payments)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.paymentDate)]))
          .watch()
          .map((rows) => rows.map((r) => r.toDomain()).toList());

  @override
  Future<void> save(Payment payment) => _db.transaction(() async {
        await _db.into(_db.payments).insertOnConflictUpdate(payment.toCompanion());
      });
}
