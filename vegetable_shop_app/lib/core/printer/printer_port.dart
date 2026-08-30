import 'dart:typed_data';

import 'printer_descriptor.dart';

/// Transport-level abstraction over a physical printer.
///
/// Implementations may drive USB, Bluetooth, or a network/ESC/POS bridge.
/// Keeps the print orchestrator independent of any specific plugin.
abstract interface class PrinterPort {
  /// Returns the printers currently visible to this transport.
  Future<List<PrinterDescriptor>> scan();

  /// Sends raw [PrintData] to [printer]. Throws a [PrinterException] on failure.
  Future<void> print(PrinterDescriptor printer, PrintData data);

  /// Releases any held connection / resources.
  Future<void> disconnect();
}

/// A printing payload: raw ESC/POS bytes, or an encoded image/PDF to fall back to.
class PrintData {
  const PrintData.escp(this.bytes) : imageBytes = null, width = null, height = null;
  const PrintData.image(this.imageBytes, this.width, this.height) : bytes = null;

  /// ESC/POS bytes for direct thermal printing.
  final Uint8List? bytes;

  /// A raster image to print when ESC/POS is not supported.
  final Uint8List? imageBytes;
  final int? width;
  final int? height;

  bool get isEscPos => bytes != null;
}

/// A printer failure with a human-readable reason.
class PrinterException implements Exception {
  const PrinterException(this.message, {this.cause});
  final String message;
  final Object? cause;

  @override
  String toString() => 'PrinterException: $message';
}
