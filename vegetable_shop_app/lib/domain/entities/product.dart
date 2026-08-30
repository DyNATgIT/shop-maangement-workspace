/// A purchasable / sellable good (vegetable, fruit, grocery, etc.).
class Product {
  const Product({
    required this.id,
    required this.name,
    this.nameHindi,
    this.unit = 'kg',
    required this.price,
    this.purchasePrice,
    this.stockQty = 0,
    this.lowStockThreshold = 5,
    this.isActive = true,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String id;
  final String name;
  final String? nameHindi;
  final String unit;
  final double price;
  final double? purchasePrice;
  final double stockQty;
  final double lowStockThreshold;
  final bool isActive;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  final bool deleted;

  Product copyWith({
    String? id,
    String? name,
    String? nameHindi,
    String? unit,
    double? price,
    double? purchasePrice,
    double? stockQty,
    double? lowStockThreshold,
    bool? isActive,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
    bool? deleted,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      nameHindi: nameHindi ?? this.nameHindi,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      stockQty: stockQty ?? this.stockQty,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  /// JSON representation used as the remote sync payload.
  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'name': name,
        'name_hindi': nameHindi,
        'unit': unit,
        'price': price,
        'purchase_price': purchasePrice,
        'stock_qty': stockQty,
        'low_stock_threshold': lowStockThreshold,
        'is_active': isActive,
        'sort_order': sortOrder,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
      };

  factory Product.fromMap(Map<String, Object?> map) => Product(
        id: map['id'] as String,
        name: map['name'] as String,
        nameHindi: map['name_hindi'] as String?,
        unit: (map['unit'] as String?) ?? 'kg',
        price: (map['price'] as num).toDouble(),
        purchasePrice: (map['purchase_price'] as num?)?.toDouble(),
        stockQty: ((map['stock_qty'] as num?) ?? 0).toDouble(),
        lowStockThreshold: ((map['low_stock_threshold'] as num?) ?? 5).toDouble(),
        isActive: (map['is_active'] as bool?) ?? true,
        sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
        createdAt: (map['created_at'] as num).toInt(),
        updatedAt: (map['updated_at'] as num).toInt(),
        deleted: (map['deleted'] as bool?) ?? false,
      );

  /// Whether this item's stock is at or below the alert threshold.
  bool get lowStock => stockQty <= lowStockThreshold;
}
