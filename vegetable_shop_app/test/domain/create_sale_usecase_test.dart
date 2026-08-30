import 'package:flutter_test/flutter_test.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/data/repositories/outbox_repository.dart';
import 'package:vegetable_shop_app/data/repositories/product_repository.dart';
import 'package:vegetable_shop_app/data/repositories/sale_repository.dart';
import 'package:vegetable_shop_app/data/repositories/settings_repository.dart';
import 'package:vegetable_shop_app/domain/entities/product.dart';
import 'package:vegetable_shop_app/domain/entities/sale.dart';
import 'package:vegetable_shop_app/domain/repositories/repositories.dart';
import 'package:vegetable_shop_app/domain/usecases/create_sale_usecase.dart';

void main() {
  late AppDatabase db;
  late CreateSaleUseCase useCase;
  late ProductRepository productRepo;

  setUp(() async {
    db = AppDatabase.memory();
    await db.ensureUserSchema();
    productRepo = DriftProductRepository(db);
    useCase = CreateSaleUseCase(
      sales: DriftSaleRepository(db),
      products: productRepo,
      settings: DriftSettingsRepository(db),
      outbox: DriftOutboxRepository(db),
    );
  });
  tearDown(() => db.close());

  test('creates a sale, assigns a bill number, deducts stock and queues sync', () async {
    // Seed a product with 10 kg stock.
    final Product tomato = Product(
      id: 'prod-1',
      name: 'Tomato',
      unit: 'kg',
      price: 30,
      stockQty: 10,
      lowStockThreshold: 5,
      createdAt: 1,
      updatedAt: 1,
    );
    await productRepo.save(tomato);

    final Sale draft = Sale(
      id: 'sale-1',
      billNumber: '',
      subtotal: 30,
      total: 30,
      items: <SaleItem>[
        SaleItem(id: 'li-1', productId: 'prod-1', productName: 'Tomato', qty: 1, price: 30, lineTotal: 30),
      ],
      createdAt: 1,
      updatedAt: 1,
    );

    final Sale saved = await useCase(draft);

    expect(saved.billNumber, '000001');

    // Stock deducted.
    final Product after = (await productRepo.getById('prod-1'))!;
    expect(after.stockQty, 9);

    // Bill persisted with items.
    final bill = await DriftSaleRepository(db).getBillDetail('sale-1');
    expect(bill, isNotNull);
    expect(bill!.items, hasLength(1));

    // Outbox has a pending sale entry.
    final pending = await DriftOutboxRepository(db).pending();
    expect(pending, hasLength(1));
    expect(pending.single.entityType, 'sale');
    expect(pending.single.entityId, 'sale-1');
  });
}
