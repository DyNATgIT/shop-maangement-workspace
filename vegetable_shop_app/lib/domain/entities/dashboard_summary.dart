import 'product.dart';
import 'sale.dart';

/// Aggregated metrics for the home dashboard.
class DashboardSummary {
  const DashboardSummary({
    this.todaySales = 0,
    this.todayBills = 0,
    this.stockValue = 0,
    this.productCount = 0,
    this.totalCustomerDue = 0,
    this.lowStock = const <Product>[],
    this.recentBills = const <Sale>[],
    this.currency = '₹',
  });

  final double todaySales;
  final int todayBills;
  final double stockValue;
  final int productCount;
  final double totalCustomerDue;
  final List<Product> lowStock;
  final List<Sale> recentBills;
  final String currency;

  bool get hasLowStock => lowStock.isNotEmpty;
}
