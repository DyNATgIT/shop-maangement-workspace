// ignore_for_file: prefer_initializing_formals
import 'package:vegetable_shop_app/core/utils/id_generator.dart';

import '../entities/payment.dart';
import '../repositories/outbox_repository.dart';
import '../repositories/repositories.dart';

/// Records a customer payment and queues it for remote sync.
class RecordPaymentUseCase {
  RecordPaymentUseCase({
    required PaymentRepository payments,
    required OutboxRepository outbox,
  })  : _payments = payments,
        _outbox = outbox;

  final PaymentRepository _payments;
  final OutboxRepository _outbox;

  Future<Payment> call(Payment draft) async {
    final Payment payment = draft.copyWith(
        id: draft.id.isEmpty ? uuidV4() : draft.id,
        updatedAt: nowMillis());
    await _payments.save(payment);
    await _outbox.enqueue(
      entityType: 'payment',
      entityId: payment.id,
      operation: 'upsert',
      payload: payment.toMap(),
    );
    return payment;
  }
}
