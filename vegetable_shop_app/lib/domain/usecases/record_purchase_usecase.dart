// ignore_for_file: prefer_initializing_formals
import 'package:vegetable_shop_app/core/utils/id_generator.dart';

import '../entities/purchase.dart';
import '../repositories/outbox_repository.dart';
import '../repositories/repositories.dart';

/// Records a mandi purchase (which also increases product stock) and queues it
/// for remote sync.
class RecordPurchaseUseCase {
  RecordPurchaseUseCase({
    required PurchaseRepository purchases,
    required OutboxRepository outbox,
  })  : _purchases = purchases,
        _outbox = outbox;

  final PurchaseRepository _purchases;
  final OutboxRepository _outbox;

  Future<Purchase> call(Purchase draft) async {
    final Purchase purchase = draft.copyWith(updatedAt: nowMillis());

    await _purchases.save(purchase);
    await _outbox.enqueue(
      entityType: 'purchase',
      entityId: purchase.id,
      operation: 'upsert',
      payload: purchase.toMap(),
    );
    return purchase;
  }
}
