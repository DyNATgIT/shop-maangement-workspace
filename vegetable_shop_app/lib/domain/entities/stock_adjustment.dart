/// Adjustments to stock: wastage, damage or manual correction.
class StockAdjustment {
  const StockAdjustment({
    required this.id,
    this.productId,
    required this.productName,
    required this.qtyDelta,
    this.reason = 'manual',
    this.note,
    required this.happenedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String id;
  final String? productId;
  final String productName;
  final double qtyDelta;
  final String reason;
  final String? note;
  final int happenedAt;
  final int createdAt;
  final int updatedAt;
  final bool deleted;

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'product_id': productId,
        'product_name': productName,
        'qty_delta': qtyDelta,
        'reason': reason,
        'note': note,
        'happened_at': happenedAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
      };

  factory StockAdjustment.fromMap(Map<String, Object?> map) => StockAdjustment(
        id: map['id'] as String,
        productId: map['product_id'] as String?,
        productName: map['product_name'] as String,
        qtyDelta: (map['qty_delta'] as num).toDouble(),
        reason: (map['reason'] as String?) ?? 'manual',
        note: map['note'] as String?,
        happenedAt: (map['happened_at'] as num).toInt(),
        createdAt: (map['created_at'] as num).toInt(),
        updatedAt: (map['updated_at'] as num).toInt(),
        deleted: (map['deleted'] as bool?) ?? false,
      );
}
