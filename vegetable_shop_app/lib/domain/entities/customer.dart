/// A shop customer with an independent udhaar (credit) balance.
class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    this.note,
    this.openingBalance = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
  });

  final String id;
  final String name;
  final String? phone;
  final String? address;
  final String? note;
  final double openingBalance;
  final bool isActive;
  final int createdAt;
  final int updatedAt;
  final bool deleted;

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    String? note,
    double? openingBalance,
    bool? isActive,
    int? createdAt,
    int? updatedAt,
    bool? deleted,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      note: note ?? this.note,
      openingBalance: openingBalance ?? this.openingBalance,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'note': note,
        'opening_balance': openingBalance,
        'is_active': isActive,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
      };

  factory Customer.fromMap(Map<String, Object?> map) => Customer(
        id: map['id'] as String,
        name: map['name'] as String,
        phone: map['phone'] as String?,
        address: map['address'] as String?,
        note: map['note'] as String?,
        openingBalance: ((map['opening_balance'] as num?) ?? 0).toDouble(),
        isActive: (map['is_active'] as bool?) ?? true,
        createdAt: (map['created_at'] as num).toInt(),
        updatedAt: (map['updated_at'] as num).toInt(),
        deleted: (map['deleted'] as bool?) ?? false,
      );
}
