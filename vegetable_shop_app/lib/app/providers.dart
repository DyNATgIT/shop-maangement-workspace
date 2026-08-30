import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/database/app_database.dart';
import '../core/printer/android_usb_printer.dart';
import '../core/printer/printer_port.dart';
import '../core/printer/printer_service.dart';
import '../core/printer/receipt_image_exporter.dart';
import '../core/sync/background_sync.dart';
import '../core/sync/connectivity_monitor.dart';
import '../core/sync/sync_cursor_store.dart';
import '../core/sync/sync_engine.dart';
import '../data/datasources/supabase_remote_sync_data_source.dart';
import '../data/repositories/customer_repository.dart';
import '../data/repositories/outbox_repository.dart';
import '../data/repositories/payment_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/purchase_repository.dart';
import '../data/repositories/reconcile_repository.dart';
import '../data/repositories/sale_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/stock_repository.dart';
import '../domain/entities/customer.dart';
import '../domain/entities/payment.dart';
import '../domain/entities/product.dart';
import '../domain/entities/purchase.dart';
import '../domain/repositories/outbox_repository.dart';
import '../domain/repositories/reconcile_repository.dart';
import '../domain/repositories/repositories.dart';
import '../domain/services/remote_sync_data_source.dart';
import '../domain/usecases/adjust_stock_usecase.dart';
import '../domain/usecases/create_sale_usecase.dart';
import '../domain/usecases/get_dashboard_summary_usecase.dart';
import '../domain/usecases/record_payment_usecase.dart';
import '../domain/usecases/record_purchase_usecase.dart';
import '../domain/usecases/save_customer_usecase.dart';
import '../domain/usecases/save_product_usecase.dart';

/// Overridden at startup with the resolved [SharedPreferences] instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider must be overridden in main()'),
);

// ── Database ──────────────────────────────────────────────────────────────
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) {
    final AppDatabase db = AppDatabase.open();
    ref.onDispose(db.close);
    return db;
  },
);

// ── Repositories (data layer) ─────────────────────────────────────────────
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => DriftProductRepository(ref.watch(appDatabaseProvider)),
);

/// Live list of active products (shared by Billing + Inventory).
final activeProductsProvider = StreamProvider<List<Product>>(
  (ref) => ref.watch(productRepositoryProvider).watchActive(),
);

/// Live list of active customers.
final activeCustomersProvider = StreamProvider<List<Customer>>(
  (ref) => ref.watch(customerRepositoryProvider).watchActive(),
);

/// Live list of recent purchases.
final recentPurchasesProvider = StreamProvider<List<Purchase>>(
  (ref) => ref.watch(purchaseRepositoryProvider).watchRecent(),
);

/// Live list of recent payments.
final recentPaymentsProvider = StreamProvider<List<Payment>>(
  (ref) => ref.watch(paymentRepositoryProvider).watchRecent(),
);
final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => DriftCustomerRepository(ref.watch(appDatabaseProvider)),
);
final saleRepositoryProvider = Provider<SaleRepository>(
  (ref) => DriftSaleRepository(ref.watch(appDatabaseProvider)),
);
final purchaseRepositoryProvider = Provider<PurchaseRepository>(
  (ref) => DriftPurchaseRepository(ref.watch(appDatabaseProvider)),
);
final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => DriftPaymentRepository(ref.watch(appDatabaseProvider)),
);
final stockRepositoryProvider = Provider<StockRepository>(
  (ref) => DriftStockRepository(ref.watch(appDatabaseProvider)),
);
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider)),
);
final outboxRepositoryProvider = Provider<OutboxRepository>(
  (ref) => DriftOutboxRepository(ref.watch(appDatabaseProvider)),
);
final reconcileRepositoryProvider = Provider<ReconcileRepository>(
  (ref) => DriftReconcileRepository(ref.watch(appDatabaseProvider)),
);

// ── Sync ──────────────────────────────────────────────────────────────────
final remoteSyncDataSourceProvider = Provider<RemoteSyncDataSource>(
  (ref) => SupabaseRemoteSyncDataSource(),
);
final syncCursorStoreProvider = Provider<SyncCursorStore>(
  (ref) => SharedPrefsSyncCursorStore(ref.watch(sharedPreferencesProvider)),
);
final syncEngineProvider = Provider<SyncEngine>(
  (ref) => SyncEngine(
        outbox: ref.watch(outboxRepositoryProvider),
        remote: ref.watch(remoteSyncDataSourceProvider),
        reconcile: ref.watch(reconcileRepositoryProvider),
        cursor: ref.watch(syncCursorStoreProvider),
      ),
);
final connectivityMonitorProvider = Provider<ConnectivityMonitor>(
  (ref) => ConnectivityPlusMonitor(),
);
final backgroundSyncProvider = Provider<BackgroundSync>(
  (ref) => BackgroundSync(
        engine: ref.watch(syncEngineProvider),
        connectivity: ref.watch(connectivityMonitorProvider),
      ),
);

// ── Printing ──────────────────────────────────────────────────────────────
final printerPortProvider = Provider<PrinterPort>((ref) => AndroidUsbPrinter());
final recentPrintersStoreProvider = Provider<RecentPrintersStore>(
  (ref) => PrefsRecentPrintersStore(ref.watch(sharedPreferencesProvider)),
);
final receiptImageExporterProvider = Provider<ReceiptImageExporter>(
  (ref) => const CanvasReceiptImageExporter(),
);
final printerServiceProvider = Provider<PrinterService>(
  (ref) => PrinterService(
        port: ref.watch(printerPortProvider),
        recent: ref.watch(recentPrintersStoreProvider),
        imageExporter: ref.watch(receiptImageExporterProvider),
      ),
);

// ── Use cases ─────────────────────────────────────────────────────────────
final createSaleUseCaseProvider = Provider<CreateSaleUseCase>(
  (ref) => CreateSaleUseCase(
        sales: ref.watch(saleRepositoryProvider),
        products: ref.watch(productRepositoryProvider),
        settings: ref.watch(settingsRepositoryProvider),
        outbox: ref.watch(outboxRepositoryProvider),
      ),
);
final getDashboardSummaryUseCaseProvider = Provider<GetDashboardSummaryUseCase>(
  (ref) => GetDashboardSummaryUseCase(
        sales: ref.watch(saleRepositoryProvider),
        products: ref.watch(productRepositoryProvider),
        customers: ref.watch(customerRepositoryProvider),
      ),
);
final saveCustomerUseCaseProvider = Provider<SaveCustomerUseCase>(
  (ref) => SaveCustomerUseCase(
        customers: ref.watch(customerRepositoryProvider),
        outbox: ref.watch(outboxRepositoryProvider),
      ),
);
final saveProductUseCaseProvider = Provider<SaveProductUseCase>(
  (ref) => SaveProductUseCase(
        products: ref.watch(productRepositoryProvider),
        outbox: ref.watch(outboxRepositoryProvider),
      ),
);
final recordPurchaseUseCaseProvider = Provider<RecordPurchaseUseCase>(
  (ref) => RecordPurchaseUseCase(
        purchases: ref.watch(purchaseRepositoryProvider),
        outbox: ref.watch(outboxRepositoryProvider),
      ),
);
final recordPaymentUseCaseProvider = Provider<RecordPaymentUseCase>(
  (ref) => RecordPaymentUseCase(
        payments: ref.watch(paymentRepositoryProvider),
        outbox: ref.watch(outboxRepositoryProvider),
      ),
);
final adjustStockUseCaseProvider = Provider<AdjustStockUseCase>(
  (ref) => AdjustStockUseCase(
        stock: ref.watch(stockRepositoryProvider),
        outbox: ref.watch(outboxRepositoryProvider),
      ),
);
