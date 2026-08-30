/// Single-row shop configuration (id == 1) shown on receipts & invoices.
class ShopSettings {
  const ShopSettings({
    this.id = 1,
    this.name = 'Fresh Sabzi Store',
    this.owner = 'Owner',
    this.address = '',
    this.phone = '',
    this.language = 'en',
    this.receiptSize = '80mm',
    this.printHindi = true,
    this.upiId = '',
    this.showUpiOnReceipt = false,
    this.receiptFooter = 'Thank you! धन्यवाद!',
    this.lowStockDefault = 5,
    this.lastBillNumber = 0,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String owner;
  final String address;
  final String phone;
  final String language;
  final String receiptSize;
  final bool printHindi;
  final String upiId;
  final bool showUpiOnReceipt;
  final String receiptFooter;
  final double lowStockDefault;
  final int lastBillNumber;
  final int updatedAt;

  ShopSettings copyWith({
    String? name,
    String? owner,
    String? address,
    String? phone,
    String? language,
    String? receiptSize,
    bool? printHindi,
    String? upiId,
    bool? showUpiOnReceipt,
    String? receiptFooter,
    double? lowStockDefault,
    int? lastBillNumber,
    int? updatedAt,
  }) =>
      ShopSettings(
        id: id,
        name: name ?? this.name,
        owner: owner ?? this.owner,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        language: language ?? this.language,
        receiptSize: receiptSize ?? this.receiptSize,
        printHindi: printHindi ?? this.printHindi,
        upiId: upiId ?? this.upiId,
        showUpiOnReceipt: showUpiOnReceipt ?? this.showUpiOnReceipt,
        receiptFooter: receiptFooter ?? this.receiptFooter,
        lowStockDefault: lowStockDefault ?? this.lowStockDefault,
        lastBillNumber: lastBillNumber ?? this.lastBillNumber,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'name': name,
        'owner': owner,
        'address': address,
        'phone': phone,
        'language': language,
        'receipt_size': receiptSize,
        'print_hindi': printHindi,
        'upi_id': upiId,
        'show_upi_on_receipt': showUpiOnReceipt,
        'receipt_footer': receiptFooter,
        'last_bill_number': lastBillNumber,
        'updated_at': updatedAt,
      };
}
