import 'dart:convert';

/// Describes a physical printer that can be targeted for a job.
class PrinterDescriptor {
  const PrinterDescriptor({
    required this.id,
    required this.name,
    this.vendorId,
    this.productId,
    this.manufacturer,
    this.connectionType = PrinterConnectionType.usb,
  });

  /// Stable id used to remember the printer across sessions.
  final String id;
  final String name;
  final int? vendorId;
  final int? productId;
  final String? manufacturer;
  final PrinterConnectionType connectionType;

  bool get isUsb => connectionType == PrinterConnectionType.usb;

  String get shortLabel =>
      manufacturer == null ? name : '$manufacturer · $name';

  /// A compact memory key for persisting in SharedPreferences.
  String toPrefs() => jsonEncode(toMap());

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'name': name,
        'vendorId': vendorId,
        'productId': productId,
        'manufacturer': manufacturer,
        'connectionType': connectionType.name,
      };

  factory PrinterDescriptor.fromPrefs(String value) =>
      PrinterDescriptor.fromMap(jsonDecode(value) as Map<String, Object?>);

  factory PrinterDescriptor.fromMap(Map<String, Object?> map) =>
      PrinterDescriptor(
        id: map['id'] as String,
        name: map['name'] as String,
        vendorId: (map['vendorId'] as num?)?.toInt(),
        productId: (map['productId'] as num?)?.toInt(),
        manufacturer: map['manufacturer'] as String?,
        connectionType: PrinterConnectionType.values.firstWhere(
          (e) => e.name == map['connectionType'],
          orElse: () => PrinterConnectionType.usb,
        ),
      );

  @override
  String toString() =>
      'Printer(id: $id, name: $name, vid: $vendorId, pid: $productId, $connectionType)';
}

enum PrinterConnectionType { usb, bluetooth, network }
