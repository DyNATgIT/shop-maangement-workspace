import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/product.dart';
import 'product_form_sheet.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(activeProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            tooltip: 'Add item',
            icon: const Icon(Icons.add),
            onPressed: () => _openAdd(context),
          ),
        ],
      ),
      body: products.when(
        loading: () => const Center(child: AppBusyIndicator(size: 32)),
        error: (e, _) => AppEmptyState(icon: Icons.error_outline, title: 'Error', message: '$e'),
        data: (list) => list.isEmpty
            ? const AppEmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'No items yet',
                message: 'Add a vegetable or item to start tracking stock.',
                action: FilledButton(onPressed: null, child: Text('Add item')),
              )
            : _list(list),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAdd(context),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _list(List<Product> list) {
    return ListView.separated(
      padding: AppSpacing.page,
      itemCount: list.length,
      separatorBuilder: (_, index) => const SizedBox(height: AppSpacing.x2),
      itemBuilder: (context, i) => InventoryTile(product: list[i]),
    );
  }

  void _openAdd(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ProductFormSheet(),
    );
  }
}

class InventoryTile extends ConsumerWidget {
  const InventoryTile({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool low = product.lowStock;
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (low ? AppColors.warning : AppColors.primary).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(product.nameHindi != null ? Icons.eco_outlined : Icons.category_outlined,
                color: low ? AppColors.warning : AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                Text('${Formats.money(product.price)} / ${product.unit}', style: AppTypography.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Formats.qty(product.stockQty, product.unit), style: AppTypography.numMedium),
              if (low)
                Text('Low', style: TextStyle(color: AppColors.warningText, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
