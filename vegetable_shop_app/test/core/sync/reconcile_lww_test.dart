import 'package:flutter_test/flutter_test.dart';
import 'package:vegetable_shop_app/core/database/app_database.dart';
import 'package:vegetable_shop_app/data/repositories/reconcile_repository.dart';

void main() {
  late AppDatabase db;
  late DriftReconcileRepository reconcile;

  setUp(() {
    db = AppDatabase.memory();
    reconcile = DriftReconcileRepository(db);
  });
  tearDown(() => db.close());

  test('applies a remote row when there is no local copy', () async {
    final applied = await reconcile.applyRemote('product', {
      'id': 'p1',
      'name': 'Tomato',
      'unit': 'kg',
      'price': 30,
      'stock_qty': 5,
      'updated_at': 100,
      'created_at': 1,
    });

    expect(applied, isTrue);
    final rows = await db.select(db.products).get();
    expect(rows.single.name, 'Tomato');
  });

  test('a newer remote row overwrites the local copy (LWW)', () async {
    await reconcile.applyRemote('product', {
      'id': 'p1',
      'name': 'Old',
      'unit': 'kg',
      'price': 10,
      'stock_qty': 1,
      'updated_at': 100,
      'created_at': 1,
    });

    final applied = await reconcile.applyRemote('product', {
      'id': 'p1',
      'name': 'New',
      'unit': 'kg',
      'price': 20,
      'stock_qty': 2,
      'updated_at': 200,
      'created_at': 1,
    });

    expect(applied, isTrue);
    final rows = await db.select(db.products).get();
    expect(rows.single.name, 'New');
    expect(rows.single.price, 20);
  });

  test('an older remote row is ignored', () async {
    await reconcile.applyRemote('product', {
      'id': 'p1',
      'name': 'Current',
      'unit': 'kg',
      'price': 10,
      'stock_qty': 1,
      'updated_at': 300,
      'created_at': 1,
    });

    final applied = await reconcile.applyRemote('product', {
      'id': 'p1',
      'name': 'Stale',
      'unit': 'kg',
      'price': 5,
      'stock_qty': 99,
      'updated_at': 100,
      'created_at': 1,
    });

    expect(applied, isFalse);
    final rows = await db.select(db.products).get();
    expect(rows.single.name, 'Current');
    expect(rows.single.stockQty, 1);
  });
}
