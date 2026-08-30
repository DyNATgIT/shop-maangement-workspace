/// Payment modes understood by the billing screen.
enum PaymentMode { cash, upi, credit }

extension PaymentModeX on PaymentMode {
  String get id => switch (this) {
        PaymentMode.cash => 'cash',
        PaymentMode.upi => 'upi',
        PaymentMode.credit => 'credit',
      };

  static PaymentMode fromId(String? id) => switch (id) {
        'upi' => PaymentMode.upi,
        'credit' => PaymentMode.credit,
        _ => PaymentMode.cash,
      };

  String get label => switch (this) {
        PaymentMode.cash => 'Cash',
        PaymentMode.upi => 'UPI',
        PaymentMode.credit => 'Udhaar (Credit)',
      };
}

/// A line item on a bill.
class SaleItem {
  const SaleItem({
    required this.id,
    this.productId,
    required this.productName,
    this.unit = 'kg',
    required this.qty,
    required this.price,
    required this.lineTotal,
  });

  final String id;
  final String? productId;
  final String productName;
  final String unit;
  final double qty;
  final double price;
  final double lineTotal;

  double get amount => lineTotal;

  SaleItem copyWith({String? id, String? productName, double? qty, double? price}) =>
      SaleItem(
        id: id ?? this.id,
        productId: productId,
        productName: productName ?? this.productName,
        unit: unit,
        qty: qty ?? this.qty,
        price: price ?? this.price,
        lineTotal: (qty ?? this.qty) * (price ?? this.price),
      );

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'product_id': productId,
        'product_name': productName,
        'unit': unit,
        'qty': qty,
        'price': price,
        'line_total': lineTotal,
      };

  factory SaleItem.fromMap(Map<String, Object?> map) => SaleItem(
        id: map['id'] as String,
        productId: map['product_id'] as String?,
        productName: map['product_name'] as String,
        unit: (map['unit'] as String?) ?? 'kg',
        qty: (map['qty'] as num).toDouble(),
        price: (map['price'] as num).toDouble(),
        lineTotal: ((map['line_total'] as num?) ?? 0).toDouble(),
      );
}

/// A completed / in-progress bill (header only; items live in [saleItems]).
class Sale {
  const Sale({
    required this.id,
    required this.billNumber,
    this.customerId,
    this.customerName = '',
    required this.subtotal,
    this.discount = 0,
    this.roundOff = 0,
    required this.total,
    this.paymentMode = PaymentMode.cash,
    this.amountPaid = 0,
    this.note,
    required this.items,
    this.printedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String id;
  final String billNumber;
  final String? customerId;
  final String customerName;
  final double subtotal;
  final double discount;
  final double roundOff;
  final double total;
  final PaymentMode paymentMode;
  final double amountPaid;
  final String? note;
  final List<SaleItem> items;
  final int? printedAt;
  final int createdAt;
  final int updatedAt;
  final bool deleted;

  bool get isCredit => paymentMode == PaymentMode.credit;
  bool get isUdhaar => paymentMode == PaymentMode.credit;
  double get change => amountPaid - total;

  Sale copyWith({
    String? billNumber,
    String? customerId,
    String? customerName,
    double? subtotal,
    double? discount,
    double? roundOff,
    double? total,
    PaymentMode? paymentMode,
    double? amountPaid,
    String? note,
    List<SaleItem>? items,
    int? printedAt,
    int? updatedAt,
    bool? deleted,
  }) {
    return Sale(
      id: id,
      billNumber: billNumber ?? this.billNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      roundOff: roundOff ?? this.roundOff,
      total: total ?? this.total,
      paymentMode: paymentMode ?? this.paymentMode,
      amountPaid: amountPaid ?? this.amountPaid,
      note: note ?? this.note,
      items: items ?? this.items,
      printedAt: printedAt ?? this.printedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'bill_number': billNumber,
        'customer_id': customerId,
        'customer_name': customerName,
        'subtotal': subtotal,
        'discount': discount,
        'round_off': roundOff,
        'total': total,
        'payment_mode': paymentMode.id,
        'amount_paid': amountPaid,
        'note': note,
        'printed_at': printedAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
      };

  factory Sale.fromMap(Map<String, Object?> map) => Sale(
        id: map['id'] as String,
        billNumber: map['bill_number'] as String,
        customerId: map['customer_id'] as String?,
        customerName: (map['customer_name'] as String?) ?? '',
        subtotal: ((map['subtotal'] as num?) ?? 0).toDouble(),
        discount: ((map['discount'] as num?) ?? 0).toDouble(),
        roundOff: ((map['round_off'] as num?) ?? 0).toDouble(),
        total: (map['total'] as num).toDouble(),
        paymentMode: PaymentModeX.fromId(map['payment_mode'] as String?),
        amountPaid: ((map['amount_paid'] as num?) ?? 0).toDouble(),
        note: map['note'] as String?,
        items: const <SaleItem>[],
        printedAt: (map['printed_at'] as num?)?.toInt(),
        createdAt: (map['created_at'] as num).toInt(),
        updatedAt: (map['updated_at'] as num).toInt(),
        deleted: (map['deleted'] as bool?) ?? false,
      );
}
