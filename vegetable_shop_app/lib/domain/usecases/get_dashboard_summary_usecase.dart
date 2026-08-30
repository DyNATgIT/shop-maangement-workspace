// ignore_for_file: prefer_initializing_formals
import '../entities/dashboard_summary.dart';
import '../entities/product.dart';
import '../repositories/repositories.dart';

/// Computes the aggregated home-dashboard metrics from local data.
class GetDashboardSummaryUseCase {
  GetDashboardSummaryUseCase({
    required SaleRepository sales,
    required ProductRepository products,
    required CustomerRepository customers,
  })  : _sales = sales,
        _products = products,
        _customers = customers;

  final SaleRepository _sales;
  final ProductRepository _products;
  final CustomerRepository _customers;

  Future<DashboardSummary> call({DateTime? on}) async {
    final DateTime day = on ?? DateTime.now();
    final List<Product> all = await _products.getActive();
    final List<Product> lowStock = await _products.lowStock();

    double stockValue = 0;
    for (final Product p in all) {
      final double unit = p.purchasePrice ?? p.price;
      stockValue += p.stockQty * (unit < 0 ? 0 : unit);
    }

    final double todaySales = await _sales.todayTotal(day);
    final int todayBills = await _sales.todayCount(day);
    final double totalDue = await _customers.totalDue();
    final recent = await _sales.getRecent(limit: 8);

    return DashboardSummary(
      todaySales: todaySales,
      todayBills: todayBills,
      stockValue: stockValue,
      productCount: all.length,
      totalCustomerDue: totalDue,
      lowStock: lowStock.take(4).toList(),
      recentBills: recent,
    );
  }
}
