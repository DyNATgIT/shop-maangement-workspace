import 'package:drift/drift.dart';

import '../utils/id_generator.dart';

/// Shared column shape used by remote-syncable tables.
///
/// Rather than a mixin (which conflicts with Drift codegen when overridden),
/// these are documented as the standard set each syncable table follows:
///  * `id` text primary key (UUID),
///  * `createdAt` / `updatedAt` epoch-millis ints driving Last-Write-Wins,
///  * `deleted` soft-delete so deletions propagate to the remote.

/// A purchasable / sellable good (vegetable, fruit, grocery, etc.).
@DataClassName('ProductRow')
class Products extends Table {
  TextColumn get id => text().clientDefault(() => uuidV4())();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get nameHindi => text().nullable()();
  TextColumn get unit => text().withDefault(const Constant('kg'))();
  RealColumn get price => real()();
  RealColumn get purchasePrice => real().nullable()();
  RealColumn get stockQty => real().withDefault(const Constant(0))();
  RealColumn get lowStockThreshold => real().withDefault(const Constant(5))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();
  IntColumn get updatedAt => integer().clientDefault(() => nowMillis())();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Customer + independent udhaar (credit) balance.
@DataClassName('CustomerRow')
class Customers extends Table {
  TextColumn get id => text().clientDefault(() => uuidV4())();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get phone => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get note => text().nullable()();
  RealColumn get openingBalance => real().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();
  IntColumn get updatedAt => integer().clientDefault(() => nowMillis())();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Bill header. `paymentMode` = `cash` | `upi` | `credit`.
@DataClassName('SaleRow')
class Sales extends Table {
  TextColumn get id => text().clientDefault(() => uuidV4())();
  TextColumn get billNumber => text()();
  TextColumn get customerId => text().nullable()();
  TextColumn get customerName => text().withDefault(const Constant(''))();
  RealColumn get subtotal => real()();
  RealColumn get discount => real().withDefault(const Constant(0))();
  RealColumn get roundOff => real().withDefault(const Constant(0))();
  RealColumn get total => real()();
  TextColumn get paymentMode => text().withDefault(const Constant('cash'))();
  RealColumn get amountPaid => real().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  IntColumn get printedAt => integer().nullable()();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();
  IntColumn get updatedAt => integer().clientDefault(() => nowMillis())();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Line items belonging to a `Sale`.
@DataClassName('SaleItemRow')
class SaleItems extends Table {
  TextColumn get id => text().clientDefault(() => uuidV4())();
  TextColumn get saleId => text().references(Sales, #id)();
  TextColumn get productId => text().nullable()();
  TextColumn get productName => text()();
  TextColumn get unit => text().withDefault(const Constant('kg'))();
  RealColumn get qty => real()();
  RealColumn get price => real()();
  RealColumn get lineTotal => real()();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Mandi / purchase entry.
@DataClassName('PurchaseRow')
class Purchases extends Table {
  TextColumn get id => text().clientDefault(() => uuidV4())();
  TextColumn get productId => text().nullable()();
  TextColumn get productName => text()();
  TextColumn get unit => text().withDefault(const Constant('kg'))();
  RealColumn get qty => real()();
  RealColumn get rate => real()();
  RealColumn get total => real()();
  TextColumn get supplierName => text().withDefault(const Constant(''))();
  TextColumn get note => text().nullable()();
  IntColumn get purchaseDate => integer()();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();
  IntColumn get updatedAt => integer().clientDefault(() => nowMillis())();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Customer payment record (toward udhaar).
@DataClassName('PaymentRow')
class Payments extends Table {
  TextColumn get id => text().clientDefault(() => uuidV4())();
  TextColumn get customerId => text()();
  RealColumn get amount => real()();
  TextColumn get mode => text().withDefault(const Constant('cash'))();
  TextColumn get note => text().nullable()();
  IntColumn get paymentDate => integer()();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();
  IntColumn get updatedAt => integer().clientDefault(() => nowMillis())();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Adjustments to stock (wastage, damage, manual correction).
@DataClassName('StockAdjustmentRow')
class StockAdjustments extends Table {
  TextColumn get id => text().clientDefault(() => uuidV4())();
  TextColumn get productId => text().nullable()();
  TextColumn get productName => text()();
  RealColumn get qtyDelta => real()();
  TextColumn get reason => text().withDefault(const Constant('manual'))();
  TextColumn get note => text().nullable()();
  IntColumn get happenedAt => integer()();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();
  IntColumn get updatedAt => integer().clientDefault(() => nowMillis())();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Single-row shop settings (id == 1).
@DataClassName('ShopSettingsRow')
class ShopSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get name => text().withDefault(const Constant('Fresh Sabzi Store'))();
  TextColumn get owner => text().withDefault(const Constant('Owner'))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get language => text().withDefault(const Constant('en'))();
  TextColumn get receiptSize => text().withDefault(const Constant('80mm'))();
  BoolColumn get printHindi => boolean().withDefault(const Constant(true))();
  TextColumn get upiId => text().withDefault(const Constant(''))();
  BoolColumn get showUpiOnReceipt => boolean().withDefault(const Constant(false))();
  TextColumn get receiptFooter => text().withDefault(const Constant('Thank you! धन्यवाद!'))();
  RealColumn get lowStockDefault => real().withDefault(const Constant(5))();
  IntColumn get lastBillNumber => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => <Column>{id};
}

/// Transactional outbox for offline-first sync.
@DataClassName('SyncOutboxRow')
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  IntColumn get createdAt => integer().clientDefault(() => nowMillis())();
  IntColumn get updatedAt => integer().clientDefault(() => nowMillis())();
  IntColumn get syncedAt => integer().nullable()();
}
