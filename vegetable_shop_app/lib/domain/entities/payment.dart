/// A customer payment record (toward their udhaar balance).
class Payment {
  const Payment({
    required this.id,
    required this.customerId,
    required this.amount,
    this.mode = 'cash',
    this.note,
    required this.paymentDate,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String id;
  final String customerId;
  final double amount;
  final String mode;
  final String? note;
  final int paymentDate;
  final int createdAt;
  final int updatedAt;
  final bool deleted;

  Payment copyWith({String? id, String? note, int? updatedAt, bool? deleted}) => Payment(
        id: id ?? this.id,
        customerId: customerId,
        amount: amount,
        mode: mode,
        note: note ?? this.note,
        paymentDate: paymentDate,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deleted: deleted ?? this.deleted,
      );

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'customer_id': customerId,
        'amount': amount,
        'mode': mode,
        'note': note,
        'payment_date': paymentDate,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
      };

  factory Payment.fromMap(Map<String, Object?> map) => Payment(
        id: map['id'] as String,
        customerId: map['customer_id'] as String,
        amount: (map['amount'] as num).toDouble(),
        mode: (map['mode'] as String?) ?? 'cash',
        note: map['note'] as String?,
        paymentDate: (map['payment_date'] as num).toInt(),
        createdAt: (map['created_at'] as num).toInt(),
        updatedAt: (map['updated_at'] as num).toInt(),
        deleted: (map['deleted'] as bool?) ?? false,
      );
}
