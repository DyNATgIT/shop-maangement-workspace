// ignore_for_file: prefer_initializing_formals
import '../entities/product.dart';
import '../entities/sale.dart';
import '../repositories/outbox_repository.dart';
import '../repositories/repositories.dart';

/// Orchestrates the offline-first billing flow:
///  1. allocate the next sequential bill number,
///  2. persist the sale + line items locally,
///  3. deduct product stock,
///  4. enqueue the sale for remote sync.
class CreateSaleUseCase {
  CreateSaleUseCase({
    required SaleRepository sales,
    required ProductRepository products,
    required SettingsRepository settings,
    required OutboxRepository outbox,
  })  : _sales = sales,
        _products = products,
        _settings = settings,
        _outbox = outbox;

  final SaleRepository _sales;
  final ProductRepository _products;
  final SettingsRepository _settings;
  final OutboxRepository _outbox;

  Future<Sale> call(Sale draft) async {
    final String billNumber = await _settings.nextBillNumber();
    final Sale sale = draft.copyWith(billNumber: billNumber);

    await _sales.saveSale(sale);

    // Deduct stock for any line item linked to a product, converting units.
    for (final SaleItem item in sale.items) {
      final String? productId = item.productId;
      if (productId == null) continue;
      final Product? product = await _products.getById(productId);
      if (product == null) continue;
      final double delta = _toProductUnit(product, item);
      await _products.adjustStock(productId, -delta);
    }

    // Queue for offline-first sync.
    await _outbox.enqueue(
      entityType: 'sale',
      entityId: sale.id,
      operation: 'upsert',
      payload: sale.toMap(),
    );

    return sale;
  }

  double _toProductUnit(Product product, SaleItem item) {
    if (product.unit == item.unit) return item.qty;
    if (product.unit == 'kg' && item.unit == 'g') return item.qty / 1000;
    return item.qty;
  }
}
