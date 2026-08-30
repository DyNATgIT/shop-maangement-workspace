import '../entities/customer.dart';
import '../entities/product.dart';
import '../entities/purchase.dart';
import '../entities/payment.dart';
import '../entities/sale.dart';
import '../entities/shop_settings.dart';
import '../entities/stock_adjustment.dart';

/// Repository contract for products/goods.
abstract interface class ProductRepository {
  Stream<List<Product>> watchActive();
  Future<List<Product>> getActive();
  Future<Product?> getById(String id);
  Future<void> save(Product product);
  Future<void> delete(String id);
  Future<List<Product>> lowStock();

  /// Atomically applies a signed [delta] to a product's stock.
  Future<void> adjustStock(String id, double delta);
}

/// Repository contract for customers.
abstract interface class CustomerRepository {
  Stream<List<Customer>> watchActive();
  Future<List<Customer>> getActive();
  Future<Customer?> getById(String id);
  Future<void> save(Customer customer);
  Future<void> delete(String id);

  /// Total outstanding udhaar across all customers.
  Future<double> totalDue();
}

/// Repository contract for sales (bills) and their line items.
abstract interface class SaleRepository {
  /// Headers for the recent-bills list; line items load on demand via [getItems].
  Stream<List<Sale>> watchRecent({int limit});
  Future<List<Sale>> getRecent({int limit});
  Future<Sale?> getBillDetail(String id);
  Future<List<SaleItem>> getItems(String saleId);
  Future<List<Sale>> getByDay(DateTime day);
  Future<double> todayTotal(DateTime day);
  Future<int> todayCount(DateTime day);
  Future<void> saveSale(Sale sale);
  Future<void> deleteSale(String id);
}

/// Repository contract for purchases.
abstract interface class PurchaseRepository {
  Stream<List<Purchase>> watchRecent();
  Future<List<Purchase>> getByDay(DateTime day);
  Future<void> save(Purchase purchase);
}

/// Repository contract for customer payments.
abstract interface class PaymentRepository {
  Stream<List<Payment>> watchRecent();
  Future<void> save(Payment payment);
}

/// Repository contract for stock adjustments (wastage / damage / correction).
abstract interface class StockRepository {
  Future<void> adjust(StockAdjustment adjustment, {required String productId});
}

/// Repository contract for shop settings.
abstract interface class SettingsRepository {
  Future<ShopSettings> get();
  Future<void> save(ShopSettings settings);
  Stream<ShopSettings> watch();

  /// Atomically allocates and persists the next sequential bill number.
  Future<String> nextBillNumber();
}
