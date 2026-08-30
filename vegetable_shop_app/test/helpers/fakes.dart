import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:vegetable_shop_app/core/printer/printer_descriptor.dart';
import 'package:vegetable_shop_app/core/printer/printer_port.dart';
import 'package:vegetable_shop_app/core/printer/printer_service.dart';
import 'package:vegetable_shop_app/core/printer/receipt.dart';
import 'package:vegetable_shop_app/core/printer/receipt_image_exporter.dart';
import 'package:vegetable_shop_app/core/sync/sync_cursor_store.dart';
import 'package:vegetable_shop_app/domain/entities/outbox_entry.dart';
import 'package:vegetable_shop_app/domain/repositories/outbox_repository.dart';
import 'package:vegetable_shop_app/domain/repositories/reconcile_repository.dart';
import 'package:vegetable_shop_app/domain/services/remote_sync_data_source.dart';

/// In-memory outbox for deterministic sync tests.
class FakeOutboxRepository implements OutboxRepository {
  final List<OutboxEntry> entries = <OutboxEntry>[];
  final StreamController<int> _count = StreamController<int>.broadcast();
  int _nextId = 1;
  int failuresPerFlush = 0;

  @override
  Stream<int> watchPendingCount() => _count.stream;

  @override
  Future<int> pendingCount() async => entries.where((e) => e.status != 'synced').length;

  @override
  Future<int> failedCount() async => entries.where((e) => e.status == 'failed').length;

  @override
  Future<void> enqueue({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, Object?> payload,
  }) async {
    entries.add(OutboxEntry(
      id: _nextId++,
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: jsonEncode(payload),
      status: 'pending',
      attempts: 0,
      createdAt: 1,
      updatedAt: 1,
    ));
  }

  @override
  Future<List<OutboxEntry>> pending({int limit = 50}) async =>
      entries.where((e) => e.status != 'synced').take(limit).toList();

  @override
  Future<void> markStarted(int id) async {
    _set(id, (e) => e.copyWith(status: 'syncing'));
  }

  @override
  Future<void> markSynced(int id) async {
    _set(id, (e) => e.copyWith(status: 'synced', syncedAt: 2, updatedAt: 2));
  }

  @override
  Future<void> markFailed(int id, String error) async {
    _set(id, (e) => e.copyWith(status: 'failed', attempts: e.attempts + 1, lastError: error));
  }

  @override
  Future<void> remove(int id) async {
    entries.removeWhere((e) => e.id == id);
  }

  void _set(int id, OutboxEntry Function(OutboxEntry) fn) {
    final int i = entries.indexWhere((e) => e.id == id);
    if (i >= 0) entries[i] = fn(entries[i]);
  }
}

/// Configurable remote sync — records calls, can throw.
class FakeRemoteSyncDataSource implements RemoteSyncDataSource {
  final List<(String, Map<String, Object?>)> upserted = <(String, Map<String, Object?>)>[];
  final List<(String, String)> deleted = <(String, String)>[];
  bool _fail = false;
  int _failCount = 0;
  int pullCalls = 0;

  /// Times to fail before succeeding.
  void failTimes(int n) {
    _fail = true;
    _failCount = n;
  }

  @override
  Future<void> upsert(String entityType, Map<String, Object?> payload) async {
    if (_fail) {
      _failCount--;
      if (_failCount <= 0) _fail = false;
      throw StateError('network down');
    }
    upserted.add((entityType, payload));
  }

  @override
  Future<void> delete(String entityType, String entityId) async {
    deleted.add((entityType, entityId));
  }

  @override
  Future<List<RemoteEntity>> pullSince({
    required int since,
    required List<String> entityTypes,
  }) async {
    pullCalls++;
    return _remoteRows;
  }

  List<RemoteEntity> _remoteRows = <RemoteEntity>[];
  void seedRemote(List<RemoteEntity> rows) => _remoteRows = rows;
}

class FakeReconcileRepository implements ReconcileRepository {
  final Map<String, Map<String, Object?>> applied = <String, Map<String, Object?>>{};
  int _count = 0;

  @override
  Future<bool> applyRemote(String entityType, Map<String, Object?> payload) async {
    _count++;
    applied[entityType] = payload;
    return _count.isEven; // apply every second row to exercise applied counts
  }
}

class FakeCursorStore implements SyncCursorStore {
  int value = 0;

  @override
  Future<int> get() async => value;

  @override
  Future<void> set(int cursor) async => value = cursor;
}

// ── Printer fakes ─────────────────────────────────────────────────────────
class FakePrinterPort implements PrinterPort {
  final List<PrinterDescriptor> devices = <PrinterDescriptor>[];
  final List<PrinterDescriptor> printCalls = <PrinterDescriptor>[];

  void addDevice(PrinterDescriptor d) => devices.add(d);

  /// If set, the printer will always fail (used to force image fallback).
  bool alwaysFail = false;

  /// If set to a 1-based call number, only that specific print call fails.
  int failOnCall = -1;
  int _call = 0;

  @override
  Future<List<PrinterDescriptor>> scan() async => List<PrinterDescriptor>.from(devices);

  @override
  Future<void> print(PrinterDescriptor printer, PrintData data) async {
    _call++;
    printCalls.add(printer);
    if (alwaysFail || _call == failOnCall) {
      throw PrinterException('device ${printer.name} rejected');
    }
  }

  @override
  Future<void> disconnect() async {}
}

class FakeRecentPrintersStore implements RecentPrintersStore {
  final List<PrinterDescriptor> printList = <PrinterDescriptor>[];

  @override
  Future<List<PrinterDescriptor>> load() async => List<PrinterDescriptor>.from(printList);

  @override
  Future<void> record(PrinterDescriptor printer) async {
    printList.removeWhere((e) => e.id == printer.id);
    printList.insert(0, printer);
  }

  @override
  Future<void> clear() async => printList.clear();
}

class FakeReceiptImageExporter implements ReceiptImageExporter {
  int exportCalls = 0;

  @override
  Future<Uint8List> export(Receipt receipt, {int? widthPx}) async {
    exportCalls++;
    return Uint8List.fromList(<int>[1, 2, 3, 4]);
  }
}

class FakeReceiptFileStore implements ReceiptFileStore {
  int saveCalls = 0;

  @override
  Future<String> save(String name, Uint8List bytes) async {
    saveCalls++;
    return '/tmp/$name';
  }
}

// ── Sampled data factories ────────────────────────────────────────────────
const PrinterDescriptor printerA = PrinterDescriptor(
  id: 'pA',
  name: 'TVS RP3200 Lite',
  vendorId: 0x0483,
  productId: 0x5740,
  manufacturer: 'TVS',
);
const PrinterDescriptor printerB = PrinterDescriptor(
  id: 'pB',
  name: 'ESC-POS Printer',
  vendorId: 0x1A86,
  productId: 0x8123,
  manufacturer: 'WCH',
);
