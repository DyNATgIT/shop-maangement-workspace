import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/customer.dart';
import 'customer_form_sheet.dart';
import 'payment_sheet.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(activeCustomersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          IconButton(
            tooltip: 'Add customer',
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => _add(context),
          ),
        ],
      ),
      body: customers.when(
        loading: () => const Center(child: AppBusyIndicator(size: 32)),
        error: (e, _) => AppEmptyState(icon: Icons.error_outline, title: 'Error', message: '$e'),
        data: (list) => list.isEmpty
            ? const AppEmptyState(
                icon: Icons.people_outline,
                title: 'No customers yet',
                message: 'Add a customer to track their udhaar and payments.',
              )
            : ListView.separated(
                padding: AppSpacing.page,
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.x2),
                itemBuilder: (context, i) => _CustomerTile(list[i]),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Add customer'),
      ),
    );
  }

  void _add(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const CustomerFormSheet(),
    );
  }
}

class _CustomerTile extends ConsumerWidget {
  const _CustomerTile(this.customer);
  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => PaymentSheet(customer: customer),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Text(
              _initial(customer.name),
              style: AppTypography.titleMedium.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                Text(customer.phone ?? 'No phone', style: AppTypography.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Balance', style: AppTypography.labelSmall),
              Text(Formats.money(customer.openingBalance), style: AppTypography.numMedium),
            ],
          ),
        ],
      ),
    );
  }

  String _initial(String name) => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
}
