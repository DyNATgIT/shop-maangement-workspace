import 'package:flutter_test/flutter_test.dart';
import 'package:vegetable_shop_app/core/printer/printer_service.dart';
import 'package:vegetable_shop_app/core/printer/receipt.dart';
import 'package:vegetable_shop_app/domain/entities/sale.dart';
import 'package:vegetable_shop_app/domain/entities/shop_settings.dart';

import '../../helpers/fakes.dart';

Receipt _receipt() {
  final ShopSettings settings = ShopSettings(updatedAt: 1);
  final Sale sale = Sale(
    id: 'sale-1',
    billNumber: '000001',
    subtotal: 100,
    total: 100,
    items: const <SaleItem>[],
    createdAt: 1,
    updatedAt: 1,
  );
  return Receipt.create(settings: settings, sale: sale);
}

void main() {
  late FakePrinterPort port;
  late FakeRecentPrintersStore recent;
  late FakeReceiptImageExporter image;
  late FakeReceiptFileStore fileStore;
  late PrinterService service;

  setUp(() {
    port = FakePrinterPort();
    recent = FakeRecentPrintersStore();
    image = FakeReceiptImageExporter();
    fileStore = FakeReceiptFileStore();
    service = PrinterService(
      port: port,
      recent: recent,
      imageExporter: image,
      fileStore: fileStore,
    );
  });

  test('no printers found → falls back to an image', () async {
    final result = await service.printReceipt(_receipt());

    expect(result, isA<PrintFallback>());
    expect(image.exportCalls, 1);
  });

  test('most recently used printer is tried first', () async {
    recent.printList.add(printerB);
    port.addDevice(printerA);
    port.addDevice(printerB);
    port.failOnCall = 1; // first target (B) fails, second (A) succeeds

    final result = await service.printReceipt(_receipt());

    expect(result, isA<PrintSuccess>());
    // B was tried first because it was the most recent.
    expect(port.printCalls.first.id, 'pB');
    expect(port.printCalls.last.id, 'pA');
  });

  test('a successful print is recorded as most-recent', () async {
    port.addDevice(printerA);

    final result = await service.printReceipt(_receipt());

    expect(result, isA<PrintSuccess>());
    expect(recent.printList.first.id, 'pA');
  });

  test('all printers fail → image fallback with a reason', () async {
    port.addDevice(printerA);
    port.addDevice(printerB);
    port.alwaysFail = true;

    final result = await service.printReceipt(_receipt());

    expect(result, isA<PrintFallback>());
    expect(image.exportCalls, 1);
    expect(fileStore.saveCalls, 1);
    expect(port.printCalls, hasLength(2));
  });
}
