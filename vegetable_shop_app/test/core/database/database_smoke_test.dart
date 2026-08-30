import 'package:flutter_test/flutter_test.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  test('ensureUserSchema creates a single settings row', () async {
    await db.ensureUserSchema();
    final rows = await db.select(db.shopSettings).get();
    expect(rows, hasLength(1));
    expect(rows.first.id, 1);
    expect(rows.first.name, 'Fresh Sabzi Store');
  });

  test('insert a product and read it back', () async {
    await db.ensureUserSchema();
    await db.into(db.products).insert(
          ProductsCompanion.insert(
            name: 'Tomato',
            unit: const Value('kg'),
            price: 30,
            stockQty: const Value(12),
            lowStockThreshold: const Value(5),
          ),
        );

    final products = await db.select(db.products).get();
    expect(products, hasLength(1));
    expect(products.first.name, 'Tomato');
    expect(products.first.stockQty, 12);
    expect(products.first.deleted, isFalse);
  });
}
