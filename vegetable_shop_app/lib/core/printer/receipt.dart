import 'package:vegetable_shop_app/domain/entities/sale.dart';
import 'package:vegetable_shop_app/domain/entities/shop_settings.dart';

/// A fully-resolved receipt ready to render (ESC/POS bytes or as an image).
class Receipt {
  const Receipt({
    required this.settings,
    required this.sale,
    required this.currency,
  });

  /// Convenience factory that resolves labels from the sale/payment.
  factory Receipt.create({
    required ShopSettings settings,
    required Sale sale,
    String currency = '₹',
  }) =>
      Receipt(settings: settings, sale: sale, currency: currency);

  final ShopSettings settings;
  final Sale sale;
  final String currency;

  String get shopName => settings.name;
  String get dateLine => _formatDate(sale.createdAt);
  String get billLabel => 'Bill No: ${sale.billNumber}';

  /// Pre-shaped receipt lines for painters / previews.
  List<ReceiptLine> get lines => _buildLines();

  List<ReceiptLine> _buildLines() {
    final List<ReceiptLine> out = <ReceiptLine>[];
    out.add(ReceiptLine(settings.name, align: ReceiptAlign.center, style: ReceiptStyle.title));
    if (settings.address.isNotEmpty) {
      out.add(ReceiptLine(settings.address, align: ReceiptAlign.center));
    }
    if (settings.phone.isNotEmpty) {
      out.add(ReceiptLine('Ph: ${settings.phone}', align: ReceiptAlign.center));
    }
    out.add(const ReceiptLine('', align: ReceiptAlign.center, style: ReceiptStyle.divider));

    out.add(ReceiptLine(billLabel, align: ReceiptAlign.left, style: ReceiptStyle.bold));
    out.add(ReceiptLine('Date: $dateLine'));
    if (sale.customerName.isNotEmpty) {
      out.add(ReceiptLine('Customer: ${sale.customerName}'));
    }
    out.add(const ReceiptLine('', style: ReceiptStyle.divider));

    for (final ReceiptLine line in _itemLines(sale.items)) {
      out.add(line);
    }

    out.add(const ReceiptLine('', style: ReceiptStyle.divider));
    out.add(ReceiptLine('Subtotal:  $currency${_amt(sale.subtotal)}', style: ReceiptStyle.bold));
    if (sale.discount > 0) {
      out.add(ReceiptLine('Discount:  -$currency${_amt(sale.discount)}'));
    }
    out.add(ReceiptLine('TOTAL:     $currency${_amt(sale.total)}',
        align: ReceiptAlign.left, style: ReceiptStyle.title));
    out.add(ReceiptLine('Paid:      $currency${_amt(sale.amountPaid)}'));
    out.add(ReceiptLine('Mode:      ${sale.paymentMode.label}'));
    out.add(const ReceiptLine('', style: ReceiptStyle.divider));

    if (settings.showUpiOnReceipt && settings.upiId.isNotEmpty) {
      out.add(ReceiptLine('Pay via UPI: ${settings.upiId}',
          align: ReceiptAlign.center, style: ReceiptStyle.bold));
      out.add(const ReceiptLine('', style: ReceiptStyle.divider));
    }

    if (settings.receiptFooter.isNotEmpty) {
      out.add(ReceiptLine(settings.receiptFooter, align: ReceiptAlign.center, style: ReceiptStyle.bold));
    }
    return out;
  }

  List<ReceiptLine> _itemLines(List<SaleItem> items) =>
      items.map((SaleItem item) => ReceiptLine(_line(item))).toList();

  String _line(SaleItem item) {
    final String qty = _qty(item.qty, item.unit);
    return '${item.productName}\n   $qty x ${_amt(item.price)}   $currency${_amt(item.lineTotal)}';
  }

  String _qty(double qty, String unit) {
    final String v = qty == qty.roundToDouble() ? qty.toStringAsFixed(0) : qty.toStringAsFixed(2);
    return '$v $unit';
  }

  String _amt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}

/// A single rendered line on the receipt.
class ReceiptLine {
  const ReceiptLine(this.text, {this.align = ReceiptAlign.left, this.style = ReceiptStyle.normal});
  final String text;
  final ReceiptAlign align;
  final ReceiptStyle style;
}

enum ReceiptAlign { left, center, right }
enum ReceiptStyle { normal, bold, header, title, divider }

String _formatDate(int epochMs) {
  final DateTime d = DateTime.fromMillisecondsSinceEpoch(epochMs);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}-${two(d.month)}-${d.year} ${two(d.hour)}:${two(d.minute)}';
}
