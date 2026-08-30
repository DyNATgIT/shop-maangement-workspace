// ignore_for_file: prefer_initializing_formals
import 'package:vegetable_shop_app/core/utils/id_generator.dart';

import '../entities/product.dart';
import '../repositories/outbox_repository.dart';
import '../repositories/repositories.dart';

/// Creates or updates a product and queues it for remote sync.
class SaveProductUseCase {
  SaveProductUseCase({
    required ProductRepository products,
    required OutboxRepository outbox,
  })  : _products = products,
        _outbox = outbox;

  final ProductRepository _products;
  final OutboxRepository _outbox;

  Future<Product> call(Product draft) async {
    final Product product = draft.id.isEmpty
        ? draft.copyWith(id: uuidV4(), createdAt: nowMillis(), updatedAt: nowMillis())
        : draft.copyWith(updatedAt: nowMillis());

    await _products.save(product);
    await _outbox.enqueue(
      entityType: 'product',
      entityId: product.id,
      operation: 'upsert',
      payload: product.toMap(),
    );
    return product;
  }
}
