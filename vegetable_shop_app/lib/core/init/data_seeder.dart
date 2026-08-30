
import '../database/app_database.dart';

/// Seeds a few demo products/customers so the app is usable immediately.
class DataSeeder {
  DataSeeder._();

  static Future<void> seedIfEmpty(AppDatabase db) async {
    final int productCount =
        await (db.select(db.products)).get().then((rows) => rows.length);
    if (productCount == 0) {
      await db.batch((batch) {
        batch.insertAll(db.products, _demoProducts());
      });
    }

    final int customerCount =
        await (db.select(db.customers)).get().then((rows) => rows.length);
    if (customerCount == 0) {
      await db.batch((batch) {
        batch.insertAll(db.customers, _demoCustomers());
      });
    }
  }

  static List<ProductsCompanion> _demoProducts() {
    final int now = DateTime.now().millisecondsSinceEpoch;
    const List<(String, String?, String, double, double)> data = <(String, String?, String, double, double)>[
      ('Tomato', 'टमाटर', 'kg', 30, 12),
      ('Potato', 'आलू', 'kg', 25, 20),
      ('Onion', 'प्याज़', 'kg', 35, 15),
      ('Green Chilli', 'हरी मिर्च', 'kg', 60, 8),
      ('Coriander', 'हरा धनिया', 'bunch', 15, 25),
      ('Banana', 'केला', 'dozen', 40, 18),
    ];
    return data.map((d) {
      final (String name, String? hi, String unit, double price, double stock) = d;
      return ProductsCompanion.insert(
        name: name,
        nameHindi: Value(hi),
        unit: Value(unit),
        price: price,
        purchasePrice: Value(price * 0.8),
        stockQty: Value(stock),
        lowStockThreshold: const Value(5),
        createdAt: Value(now),
        updatedAt: Value(now),
      );
    }).toList();
  }

  static List<CustomersCompanion> _demoCustomers() {
    final int now = DateTime.now().millisecondsSinceEpoch;
    return <CustomersCompanion>[
      CustomersCompanion.insert(
        name: 'Ramesh Kumar',
        phone: const Value('9876543210'),
        openingBalance: const Value(0),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
      CustomersCompanion.insert(
        name: 'Sunita Devi',
        phone: const Value('9123456780'),
        openingBalance: const Value(120),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    ];
  }
}
