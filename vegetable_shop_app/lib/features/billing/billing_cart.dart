import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/sale.dart';

double _roundTo(double v, int places) {
  final double factor = _pow10(places);
  return (v * factor).roundToDouble() / factor;
}

double _pow10(int n) {
  double r = 1;
  for (int i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

/// A line item in the in-progress cart.
class CartLine {
  const CartLine({
    this.productId,
    required this.name,
    this.unit = 'kg',
    required this.price,
    this.qty = 1,
  });

  final String? productId;
  final String name;
  final String unit;
  final double price;
  final double qty;

  double get lineTotal => _roundTo(qty * price, 2);
  double get baseQty => unit == 'g' ? qty / 1000 : qty;

  CartLine copyWith({double? qty}) => CartLine(
        productId: productId,
        name: name,
        unit: unit,
        price: price,
        qty: qty ?? this.qty,
      );
}

class BillingCartState {
  const BillingCartState({
    this.lines = const <CartLine>[],
    this.customerId,
    this.customerName = '',
    this.paymentMode = PaymentMode.cash,
    this.discount = 0,
  });

  final List<CartLine> lines;
  final String? customerId;
  final String customerName;
  final PaymentMode paymentMode;
  final double discount;

  bool get isEmpty => lines.isEmpty;

  double get subtotal => _roundTo(
      lines.fold<double>(0, (sum, l) => sum + l.lineTotal), 2);

  double get discountClamped => discount.clamp(0, subtotal).toDouble();

  double get totalBeforeRound => subtotal - discountClamped;

  /// Rounds to the nearest whole rupee.
  double get total => totalBeforeRound.roundToDouble();

  double get roundOff => total - totalBeforeRound;

  int get itemCount => lines.length;

  BillingCartState copyWith({
    List<CartLine>? lines,
    String? customerId,
    String? customerName,
    PaymentMode? paymentMode,
    double? discount,
  }) =>
      BillingCartState(
        lines: lines ?? this.lines,
        customerId: customerId ?? this.customerId,
        customerName: customerName ?? this.customerName,
        paymentMode: paymentMode ?? this.paymentMode,
        discount: discount ?? this.discount,
      );
}

class BillingCartController extends StateNotifier<BillingCartState> {
  BillingCartController() : super(const BillingCartState());

  void addProduct(Product product) {
    final lines = <CartLine>[...state.lines];
    final int idx = lines.indexWhere((l) => l.productId == product.id);
    if (idx >= 0) {
      lines[idx] = lines[idx].copyWith(qty: lines[idx].qty + _step(product.unit));
    } else {
      lines.add(CartLine(
        productId: product.id,
        name: product.name,
        unit: product.unit,
        price: product.price,
        qty: _step(product.unit),
      ));
    }
    state = state.copyWith(lines: lines);
  }

  void setQty(int index, double qty) {
    final lines = <CartLine>[...state.lines];
    if (qty <= 0) {
      lines.removeAt(index);
    } else {
      lines[index] = lines[index].copyWith(qty: qty);
    }
    state = state.copyWith(lines: lines);
  }

  void removeAt(int index) {
    final lines = <CartLine>[...state.lines]..removeAt(index);
    state = state.copyWith(lines: lines);
  }

  void clear() => state = const BillingCartState();

  void setCustomer(String? id, String name) =>
      state = state.copyWith(customerId: id, customerName: name);

  void setPaymentMode(PaymentMode mode) =>
      state = state.copyWith(paymentMode: mode);

  void setDiscount(double discount) => state = state.copyWith(discount: discount);

  /// Builds a complete [Sale] for persistence (bill number assigned by use case).
  Sale toSale() {
    final int now = nowMillis();
    return Sale(
      id: uuidV4(),
      billNumber: '',
      customerId: state.customerId,
      customerName: state.customerName,
      subtotal: state.subtotal,
      discount: state.discountClamped,
      roundOff: state.roundOff,
      total: state.total,
      paymentMode: state.paymentMode,
      amountPaid: state.paymentMode == PaymentMode.cash ? state.total : 0,
      items: state.lines
          .map((l) => SaleItem(
                id: uuidV4(),
                productId: l.productId,
                productName: l.name,
                unit: l.unit,
                qty: l.qty,
                price: l.price,
                lineTotal: l.lineTotal,
              ))
          .toList(),
      createdAt: now,
      updatedAt: now,
    );
  }

  double _step(String unit) {
    if (unit == 'kg') return 0.5;
    if (unit == 'g') return 50;
    return 1;
  }
}

final billingCartControllerProvider =
    StateNotifierProvider<BillingCartController, BillingCartState>(
  (ref) => BillingCartController(),
);
