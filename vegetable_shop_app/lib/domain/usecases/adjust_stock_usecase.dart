// ignore_for_file: prefer_initializing_formals
import 'package:vegetable_shop_app/core/utils/id_generator.dart';

import '../entities/stock_adjustment.dart';
import '../repositories/outbox_repository.dart';
import '../repositories/repositories.dart';

/// Applies a wastage/damage/manual stock adjustment and queues it for sync.
class AdjustStockUseCase {
  AdjustStockUseCase({
    required StockRepository stock,
    required OutboxRepository outbox,
  })  : _stock = stock,
        _outbox = outbox;

  final StockRepository _stock;
  final OutboxRepository _outbox;

  Future<StockAdjustment> call(StockAdjustment draft, {required String productId}) async {
    final StockAdjustment adjustment = StockAdjustment(
      id: draft.id.isEmpty ? uuidV4() : draft.id,
      productId: draft.productId,
      productName: draft.productName,
      qtyDelta: draft.qtyDelta,
      reason: draft.reason,
      note: draft.note,
      happenedAt: draft.happenedAt,
      createdAt: draft.createdAt == 0 ? nowMillis() : draft.createdAt,
      updatedAt: nowMillis(),
      deleted: draft.deleted,
    );

    await _stock.adjust(adjustment, productId: productId);
    await _outbox.enqueue(
      entityType: 'stock_adjustment',
      entityId: adjustment.id,
      operation: 'upsert',
      payload: adjustment.toMap(),
    );
    return adjustment;
  }
}
