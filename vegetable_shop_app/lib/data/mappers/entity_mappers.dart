import 'package:vegetable_shop_app/core/database/app_database.dart' hide ShopSettings;
import 'package:vegetable_shop_app/domain/entities/customer.dart';
import 'package:vegetable_shop_app/domain/entities/outbox_entry.dart';
import 'package:vegetable_shop_app/domain/entities/product.dart';
import 'package:vegetable_shop_app/domain/entities/purchase.dart';
import 'package:vegetable_shop_app/domain/entities/payment.dart';
import 'package:vegetable_shop_app/domain/entities/sale.dart';
import 'package:vegetable_shop_app/domain/entities/shop_settings.dart';
import 'package:vegetable_shop_app/domain/entities/stock_adjustment.dart';

// ── Product ──────────────────────────────────────────────────────────────
extension ProductRowMapper on ProductRow {
  Product toDomain() => Product(
        id: id,
        name: name,
        nameHindi: nameHindi,
        unit: unit,
        price: price,
        purchasePrice: purchasePrice,
        stockQty: stockQty,
        lowStockThreshold: lowStockThreshold,
        isActive: isActive,
        sortOrder: sortOrder,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deleted: deleted,
      );
}

extension ProductMapper on Product {
  ProductsCompanion toCompanion() => ProductsCompanion.insert(
        id: Value(id),
        name: name,
        nameHindi: Value(nameHindi),
        unit: Value(unit),
        price: price,
        purchasePrice: Value(purchasePrice),
        stockQty: Value(stockQty),
        lowStockThreshold: Value(lowStockThreshold),
        isActive: Value(isActive),
        sortOrder: Value(sortOrder),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deleted: Value(deleted),
      );
}

// ── Customer ─────────────────────────────────────────────────────────────
extension CustomerRowMapper on CustomerRow {
  Customer toDomain() => Customer(
        id: id,
        name: name,
        phone: phone,
        address: address,
        note: note,
        openingBalance: openingBalance,
        isActive: isActive,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deleted: deleted,
      );
}

extension CustomerMapper on Customer {
  CustomersCompanion toCompanion() => CustomersCompanion.insert(
        id: Value(id),
        name: name,
        phone: Value(phone),
        address: Value(address),
        note: Value(note),
        openingBalance: Value(openingBalance),
        isActive: Value(isActive),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deleted: Value(deleted),
      );
}

// ── Sale ─────────────────────────────────────────────────────────────────
extension SaleRowMapper on SaleRow {
  Sale toDomain({List<SaleItem> items = const <SaleItem>[]}) => Sale(
        id: id,
        billNumber: billNumber,
        customerId: customerId,
        customerName: customerName,
        subtotal: subtotal,
        discount: discount,
        roundOff: roundOff,
        total: total,
        paymentMode: PaymentModeX.fromId(paymentMode),
        amountPaid: amountPaid,
        note: note,
        items: items,
        printedAt: printedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deleted: deleted,
      );
}

extension SaleItemRowMapper on SaleItemRow {
  SaleItem toDomain() => SaleItem(
        id: id,
        productId: productId,
        productName: productName,
        unit: unit,
        qty: qty,
        price: price,
        lineTotal: lineTotal,
      );
}

extension SaleMapper on Sale {
  SalesCompanion toCompanion() => SalesCompanion.insert(
        id: Value(id),
        billNumber: billNumber,
        customerId: Value(customerId),
        customerName: Value(customerName),
        subtotal: subtotal,
        discount: Value(discount),
        roundOff: Value(roundOff),
        total: total,
        paymentMode: Value(paymentMode.id),
        amountPaid: Value(amountPaid),
        note: Value(note),
        printedAt: Value(printedAt),
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deleted: Value(deleted),
      );
}

extension SaleItemMapper on SaleItem {
  SaleItemsCompanion toCompanion(String saleId) => SaleItemsCompanion.insert(
        saleId: saleId,
        id: Value(id),
        productId: Value(productId),
        productName: productName,
        unit: Value(unit),
        qty: qty,
        price: price,
        lineTotal: lineTotal,
      );
}

// ── Purchase ─────────────────────────────────────────────────────────────
extension PurchaseRowMapper on PurchaseRow {
  Purchase toDomain() => Purchase(
        id: id,
        productId: productId,
        productName: productName,
        unit: unit,
        qty: qty,
        rate: rate,
        total: total,
        supplierName: supplierName,
        note: note,
        purchaseDate: purchaseDate,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deleted: deleted,
      );
}

extension PurchaseMapper on Purchase {
  PurchasesCompanion toCompanion() => PurchasesCompanion.insert(
        id: Value(id),
        productId: Value(productId),
        productName: productName,
        unit: Value(unit),
        qty: qty,
        rate: rate,
        total: total,
        supplierName: Value(supplierName),
        note: Value(note),
        purchaseDate: purchaseDate,
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deleted: Value(deleted),
      );
}

// ── Payment ──────────────────────────────────────────────────────────────
extension PaymentRowMapper on PaymentRow {
  Payment toDomain() => Payment(
        id: id,
        customerId: customerId,
        amount: amount,
        mode: mode,
        note: note,
        paymentDate: paymentDate,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deleted: deleted,
      );
}

extension PaymentMapper on Payment {
  PaymentsCompanion toCompanion() => PaymentsCompanion.insert(
        id: Value(id),
        customerId: customerId,
        amount: amount,
        mode: Value(mode),
        note: Value(note),
        paymentDate: paymentDate,
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deleted: Value(deleted),
      );
}

// ── Stock adjustment ─────────────────────────────────────────────────────
extension StockAdjustmentMapper on StockAdjustment {
  StockAdjustmentsCompanion toCompanion() => StockAdjustmentsCompanion.insert(
        id: Value(id),
        productId: Value(productId),
        productName: productName,
        qtyDelta: qtyDelta,
        reason: Value(reason),
        note: Value(note),
        happenedAt: happenedAt,
        createdAt: Value(createdAt),
        updatedAt: Value(updatedAt),
        deleted: Value(deleted),
      );
}

extension StockAdjustmentRowMapper on StockAdjustmentRow {
  StockAdjustment toDomain() => StockAdjustment(
        id: id,
        productId: productId,
        productName: productName,
        qtyDelta: qtyDelta,
        reason: reason,
        note: note,
        happenedAt: happenedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deleted: deleted,
      );
}

// ── Outbox ───────────────────────────────────────────────────────────────
extension SyncOutboxRowMapper on SyncOutboxRow {
  OutboxEntry toDomain() => OutboxEntry(
        id: id,
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: payload,
        status: status,
        attempts: attempts,
        createdAt: createdAt,
        updatedAt: updatedAt,
        syncedAt: syncedAt,
        lastError: lastError,
      );
}

// ── Settings ─────────────────────────────────────────────────────────────
extension ShopSettingsRowMapper on ShopSettingsRow {
  ShopSettings toDomain() => ShopSettings(
        id: id,
        name: name,
        owner: owner,
        address: address,
        phone: phone,
        language: language,
        receiptSize: receiptSize,
        printHindi: printHindi,
        upiId: upiId,
        showUpiOnReceipt: showUpiOnReceipt,
        receiptFooter: receiptFooter,
        lowStockDefault: lowStockDefault,
        lastBillNumber: lastBillNumber,
        updatedAt: updatedAt,
      );
}

extension ShopSettingsMapper on ShopSettings {
  ShopSettingsCompanion toCompanion() => ShopSettingsCompanion(
        id: const Value<int>(1),
        name: Value(name),
        owner: Value(owner),
        address: Value(address),
        phone: Value(phone),
        language: Value(language),
        receiptSize: Value(receiptSize),
        printHindi: Value(printHindi),
        upiId: Value(upiId),
        showUpiOnReceipt: Value(showUpiOnReceipt),
        receiptFooter: Value(receiptFooter),
        lowStockDefault: Value(lowStockDefault),
        lastBillNumber: Value(lastBillNumber),
        updatedAt: Value(updatedAt),
      );
}
