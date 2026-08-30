/// A mandi / supplier purchase entry.
class Purchase {
  const Purchase({
    required this.id,
    this.productId,
    required this.productName,
    this.unit = 'kg',
    required this.qty,
    required this.rate,
    required this.total,
    this.supplierName = '',
    this.note,
    required this.purchaseDate,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String id;
  final String? productId;
  final String productName;
  final String unit;
  final double qty;
  final double rate;
  final double total;
  final String supplierName;
  final String? note;
  final int purchaseDate;
  final int createdAt;
  final int updatedAt;
  final bool deleted;

  Purchase copyWith({
    String? productName,
    double? qty,
    double? rate,
    double? total,
    String? supplierName,
    String? note,
    int? updatedAt,
    bool? deleted,
  }) =>
      Purchase(
        id: id,
        productId: productId,
        productName: productName ?? this.productName,
        unit: unit,
        qty: qty ?? this.qty,
        rate: rate ?? this.rate,
        total: total ?? this.total,
        supplierName: supplierName ?? this.supplierName,
        note: note ?? this.note,
        purchaseDate: purchaseDate,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deleted: deleted ?? this.deleted,
      );

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'product_id': productId,
        'product_name': productName,
        'unit': unit,
        'qty': qty,
        'rate': rate,
        'total': total,
        'supplier_name': supplierName,
        'note': note,
        'purchase_date': purchaseDate,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
      };

  factory Purchase.fromMap(Map<String, Object?> map) => Purchase(
        id: map['id'] as String,
        productId: map['product_id'] as String?,
        productName: map['product_name'] as String,
        unit: (map['unit'] as String?) ?? 'kg',
        qty: (map['qty'] as num).toDouble(),
        rate: (map['rate'] as num).toDouble(),
        total: ((map['total'] as num?) ?? 0).toDouble(),
        supplierName: (map['supplier_name'] as String?) ?? '',
        note: map['note'] as String?,
        purchaseDate: (map['purchase_date'] as num).toInt(),
        createdAt: (map['created_at'] as num).toInt(),
        updatedAt: (map['updated_at'] as num).toInt(),
        deleted: (map['deleted'] as bool?) ?? false,
      );
}
