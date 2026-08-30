import 'dart:io';

import 'package:flutter_usb_printer/flutter_usb_printer.dart';

import 'printer_descriptor.dart';
import 'printer_port.dart';

/// [PrinterPort] backed by the `flutter_usb_printer` plugin (Android-only).
///
/// Uses the plugin's atomic `sendData(vendorId, productId, bytes)` call, which
/// selects the device (requesting USB permission if needed) and writes the data
/// in a single native operation — avoiding the race between separate
/// `connect()` + `write()` calls described by the plugin author.
class AndroidUsbPrinter implements PrinterPort {
  AndroidUsbPrinter({FlutterUsbPrinter? delegate})
      : _delegate = delegate ?? FlutterUsbPrinter();

  final FlutterUsbPrinter _delegate;

  @override
  Future<List<PrinterDescriptor>> scan() async {
    if (!Platform.isAndroid) return <PrinterDescriptor>[];
    try {
      final List<Map<String, dynamic>> raw =
          await FlutterUsbPrinter.getUSBDeviceList();
      return raw.map(_mapDevice).toList();
    } on Object {
      return <PrinterDescriptor>[];
    }
  }

  PrinterDescriptor _mapDevice(Map<String, dynamic> m) {
    final String? deviceId = (m['deviceId'] as String?)?.trim();
    final String name =
        (m['productName'] as String?) ?? (m['deviceName'] as String?) ?? 'USB Printer';
    return PrinterDescriptor(
      id: deviceId ?? name,
      name: name,
      vendorId: int.tryParse((m['vendorId'] as String?) ?? ''),
      productId: int.tryParse((m['productId'] as String?) ?? ''),
      manufacturer: m['manufacturer'] as String?,
      connectionType: PrinterConnectionType.usb,
    );
  }

  @override
  Future<void> print(PrinterDescriptor printer, PrintData data) async {
    if (!Platform.isAndroid) {
      throw const PrinterException('Direct USB printing is only available on Android.');
    }
    final int? vid = printer.vendorId;
    final int? pid = printer.productId;
    if (vid == null || pid == null) {
      throw const PrinterException('USB printer is missing vendor/product id.');
    }
    final bytes = data.isEscPos ? data.bytes : data.imageBytes;
    if (bytes == null || bytes.isEmpty) {
      throw const PrinterException('Nothing to print.');
    }

    final bool? ok = await _delegate.sendData(vid, pid, bytes);
    if (ok != true) {
      throw const PrinterException('The printer did not accept the data.');
    }
  }

  @override
  Future<void> disconnect() async {
    if (!Platform.isAndroid) return;
    await _delegate.close();
  }
}
