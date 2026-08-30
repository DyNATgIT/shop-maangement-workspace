import 'package:intl/intl.dart';

/// A tiny formatting helper used across the app.
class Formats {
  Formats._();

  static final NumberFormat _money = NumberFormat('#,##,##0.00');
  static const String rupee = '₹';

  /// Formats a currency amount without the symbol, e.g. `1,234.50`.
  static String amount(double v) => _money.format(v);

  /// Formats money with the rupee symbol.
  static String money(double v) => '$rupee${amount(v)}';

  /// Renders a quantity nicely (no trailing decimals for whole numbers).
  static String qty(double v, String unit) {
    final String x = v == v.roundToDouble()
        ? v.toStringAsFixed(0)
        : v.toStringAsFixed(2);
    return '$x $unit';
  }

  static String time(int epochMs) {
    final DateTime t = DateTime.fromMillisecondsSinceEpoch(epochMs);
    final String hh = t.hour.toString().padLeft(2, '0');
    final String mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String date(int epochMs) {
    final DateTime d = DateTime.fromMillisecondsSinceEpoch(epochMs);
    return DateFormat('dd MMM yyyy').format(d);
  }
}
