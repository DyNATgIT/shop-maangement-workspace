import 'package:flutter_test/flutter_test.dart';
import 'package:vegetable_shop_app/domain/entities/product.dart';
import 'package:vegetable_shop_app/domain/entities/sale.dart';
import 'package:vegetable_shop_app/features/billing/billing_cart.dart';

Product _product({String id = 'p1', double price = 30, String unit = 'kg'}) =>
    Product(id: id, name: 'Tomato', unit: unit, price: price, createdAt: 1, updatedAt: 1);

void main() {
  late BillingCartController cart;

  setUp(() {
    cart = BillingCartController();
  });

  test('adding a product the first time creates a line', () {
    cart.addProduct(_product());
    expect(cart.state.lines, hasLength(1));
    expect(cart.state.lines.single.productId, 'p1');
  });

  test('re-adding the same product increments its quantity', () {
    cart.addProduct(_product(unit: 'kg'));
    cart.addProduct(_product(unit: 'kg'));
    expect(cart.state.lines, hasLength(1));
    expect(cart.state.lines.single.qty, 1);
  });

  test('subtotal, discount clamp and round-off are correct', () {
    cart.addProduct(_product(price: 30)); // qty 0.5 -> 15
    cart.setDiscount(5);
    final BillingCartState s = cart.state;
    final double subtotal = s.subtotal;
    final double clamped = s.discountClamped;
    final double total = s.total;
    expect(s.lines, hasLength(1));
    expect(subtotal, closeTo(15, 0.001));
    expect(clamped, closeTo(5, 0.001));
    expect(total, closeTo(10, 0.001));
  });

  test('removing a line empties the cart', () {
    cart.addProduct(_product());
    cart.removeAt(0);
    expect(cart.state.isEmpty, isTrue);
  });

  test('toSale produces a bill with cash default', () {
    cart.addProduct(_product(price: 30));
    final Sale sale = cart.toSale();
    expect(sale.items, hasLength(1));
    expect(sale.total, closeTo(15, 0.001));
    expect(sale.paymentMode, PaymentMode.cash);
    expect(sale.billNumber, isEmpty);
  });

  test('setting a customer and credit mode reflects in the sale', () {
    cart.addProduct(_product(price: 30));
    cart.setCustomer('c1', 'Ramesh');
    cart.setPaymentMode(PaymentMode.credit);
    final Sale sale = cart.toSale();
    expect(sale.customerId, 'c1');
    expect(sale.customerName, 'Ramesh');
    expect(sale.isCredit, isTrue);
  });
}
