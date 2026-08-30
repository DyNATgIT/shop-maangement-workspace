// ignore_for_file: prefer_initializing_formals
import 'package:vegetable_shop_app/core/utils/id_generator.dart';

import '../entities/customer.dart';
import '../repositories/outbox_repository.dart';
import '../repositories/repositories.dart';

/// Creates or updates a customer and queues it for remote sync.
class SaveCustomerUseCase {
  SaveCustomerUseCase({
    required CustomerRepository customers,
    required OutboxRepository outbox,
  })  : _customers = customers,
        _outbox = outbox;

  final CustomerRepository _customers;
  final OutboxRepository _outbox;

  Future<Customer> call(Customer draft) async {
    final Customer customer = draft.id.isEmpty
        ? draft.copyWith(id: uuidV4(), createdAt: nowMillis(), updatedAt: nowMillis())
        : draft.copyWith(updatedAt: nowMillis());

    await _customers.save(customer);
    await _outbox.enqueue(
      entityType: 'customer',
      entityId: customer.id,
      operation: 'upsert',
      payload: customer.toMap(),
    );
    return customer;
  }
}
