// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'printer_descriptor.dart';
import 'printer_port.dart';
import 'receipt.dart';
import 'receipt_builder.dart';
import 'receipt_image_exporter.dart';

/// Live feedback emitted while a print job runs.
class PrintFeedback {
  const PrintFeedback(this.stage, this.message);
  final PrintStage stage;
  final String message;
}

enum PrintStage {
  idle,
  scanning,
  connecting,
  sending,
  success,
  fallback,
  failed,
}

/// Outcome of a print job.
sealed class PrintResult {
  const PrintResult();
}

class PrintSuccess extends PrintResult {
  const PrintSuccess(this.printer);
  final PrinterDescriptor printer;
}

class PrintFallback extends PrintResult {
  const PrintFallback({required this.imagePath, required this.reason, this.lastPrinter});
  final String imagePath;
  final String reason;
  final PrinterDescriptor? lastPrinter;
}

class PrintFailure extends PrintResult {
  const PrintFailure(this.message);
  final String message;
}

/// Persists a rendered image somewhere accessible (temp dir / gallery).
abstract interface class ReceiptFileStore {
  Future<String> save(String name, Uint8List bytes);
}

/// Stores images in the app's temporary directory via path_provider.
class TempDirReceiptFileStore implements ReceiptFileStore {
  const TempDirReceiptFileStore();

  @override
  Future<String> save(String name, Uint8List bytes) async {
    final Directory dir = await getTemporaryDirectory();
    final File file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}

/// Remembers the last few printers used, most-recent first.
abstract interface class RecentPrintersStore {
  Future<List<PrinterDescriptor>> load();
  Future<void> record(PrinterDescriptor printer);
  Future<void> clear();
}

class PrefsRecentPrintersStore implements RecentPrintersStore {
  PrefsRecentPrintersStore(this._prefs);
  final SharedPreferences _prefs;

  static const String _key = 'recent_printers_v1';
  static const int _max = 4;

  @override
  Future<List<PrinterDescriptor>> load() async {
    final List<String> raw = _prefs.getStringList(_key) ?? <String>[];
    return raw.map(PrinterDescriptor.fromPrefs).toList();
  }

  @override
  Future<void> record(PrinterDescriptor printer) async {
    final List<PrinterDescriptor> current = await load();
    current.removeWhere((e) => e.id == printer.id);
    current.insert(0, printer);
    final List<String> next = current.take(_max).map((e) => e.toPrefs()).toList();
    await _prefs.setStringList(_key, next);
  }

  @override
  Future<void> clear() => _prefs.remove(_key);
}

/// Orchestrates high-quality printing:
///  1. scan available printers,
///  2. try the most-recently-used printers first,
///  3. on total failure, auto-export the receipt as an image + explain why.
class PrinterService {
  PrinterService({
    required PrinterPort port,
    required RecentPrintersStore recent,
    required ReceiptImageExporter imageExporter,
    ReceiptFileStore? fileStore,
  })  : _port = port,
        _recent = recent,
        _image = imageExporter,
        _fileStore = fileStore ?? const TempDirReceiptFileStore();

  final PrinterPort _port;
  final RecentPrintersStore _recent;
  final ReceiptImageExporter _image;
  final ReceiptFileStore _fileStore;

  final StreamController<PrintFeedback> _feedback = StreamController.broadcast();
  Stream<PrintFeedback> get feedback => _feedback.stream;

  Future<void> dispose() async {
    await _feedback.close();
    await _port.disconnect();
  }

  Future<List<PrinterDescriptor>> scan() async {
    _emit(PrintStage.scanning, 'Scanning for printers…');
    final List<PrinterDescriptor> found = await _port.scan();
    return found;
  }

  /// One-tap print: tries remembered printers, then the rest, then falls back
  /// to an image. Exposes granular feedback via [feedback].
  Future<PrintResult> printReceipt(Receipt receipt) async {
    final List<PrinterDescriptor> recentList = await _recent.load();
    final List<PrinterDescriptor> found = await _port.scan();

    final List<PrinterDescriptor> ordered = _orderedRecentThenScanned(recentList, found);
    if (ordered.isEmpty) {
      _emit(PrintStage.fallback, 'No printer was found connected. Saving as image.');
      return _fallback(receipt, 'No printer was found connected.');
    }

    final List<PrinterDescriptor> targets = ordered.take(3).toList();
    final PrinterDescriptor last = targets.first;
    Object? lastError;
    for (final PrinterDescriptor printer in targets) {
      _emit(PrintStage.connecting, 'Connecting to ${printer.name}…');
      try {
        _emit(PrintStage.sending, 'Sending to ${printer.name}…');
        await _port.print(
          printer,
          PrintData.escp(EscPosReceiptBuilder().build(receipt)),
        );
        await _recent.record(printer);
        _emit(PrintStage.success, 'Printed on ${printer.name}');
        return PrintSuccess(printer);
      } on Object catch (e) {
        lastError = e;
        _emit(PrintStage.fallback, '${printer.name} failed. Trying next…');
      }
    }

    _emit(
      PrintStage.fallback,
      'Printing failed (${lastError ?? 'unknown'}). Saving receipt as image instead.',
    );
    return _fallback(receipt, lastError?.toString() ?? 'Printer error', lastPrinter: last);
  }

  /// Orders candidates: recently-used (most recent first), then remaining
  /// scanned printers, deduplicated.
  List<PrinterDescriptor> _orderedRecentThenScanned(
    List<PrinterDescriptor> recent,
    List<PrinterDescriptor> found,
  ) {
    final List<PrinterDescriptor> ordered = <PrinterDescriptor>[];
    final Set<String> seen = <String>{};
    for (final PrinterDescriptor c in <PrinterDescriptor>[...recent, ...found]) {
      final String key = c.isUsb ? '${c.vendorId}:${c.productId}' : c.id;
      if (seen.contains(key)) continue;
      seen.add(key);
      ordered.add(c);
    }
    return ordered;
  }

  Future<PrintResult> _fallback(Receipt receipt, String reason,
      {PrinterDescriptor? lastPrinter}) async {
    try {
      final Uint8List png = await _image.export(receipt, widthPx: 560);
      final String path = await _fileStore.save('receipt_${receipt.sale.billNumber}.png', png);
      _emit(PrintStage.fallback, 'Receipt saved as image.');
      return PrintFallback(imagePath: path, reason: reason, lastPrinter: lastPrinter);
    } on Object catch (e) {
      _emit(PrintStage.failed, 'Could not save receipt image: $e');
      return PrintFailure('Could not save receipt image: $e');
    }
  }

  void _emit(PrintStage stage, String message) {
    _feedback.add(PrintFeedback(stage, message));
  }
}
