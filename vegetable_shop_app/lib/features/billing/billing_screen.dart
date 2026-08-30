import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_shadows.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/product.dart';
import 'billing_cart.dart';
import 'checkout_sheet.dart';

// (activeProductsProvider now lives in app/providers.dart)

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key});

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(activeProductsProvider);
    final cart = ref.watch(billingCartControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Billing'),
            SizedBox(height: 2),
            Text('Tap items to add to the bill', style: AppTypography.caption),
          ],
        ),
      ),
      body: Column(
        children: [
          _searchBar(),
          Expanded(
            child: products.when(
              loading: () => const Center(child: AppBusyIndicator(size: 32)),
              error: (e, _) => AppEmptyState(
                icon: Icons.error_outline,
                title: 'Could not load products',
                message: '$e',
              ),
              data: (list) => _grid(list),
            ),
          ),
          if (!cart.isEmpty) _cartBar(context),
        ],
      ),
      floatingActionButton: cart.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openCheckout(context),
              icon: const Icon(Icons.check),
              label: Text('Bill  ${Formats.money(cart.total)}'),
            ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.x4, AppSpacing.x2, AppSpacing.x4, AppSpacing.x2),
      child: TextField(
        controller: _search,
        onChanged: (v) => setState(() => _query = v.toLowerCase()),
        decoration: const InputDecoration(
          hintText: 'Search vegetables…',
          prefixIcon: Icon(Icons.search),
        ),
      ),
    );
  }

  Widget _grid(List<Product> all) {
    final List<Product> visible = _query.isEmpty
        ? all
        : all.where((p) => p.name.toLowerCase().contains(_query)).toList();

    if (visible.isEmpty) {
      return const AppEmptyState(
        icon: Icons.search_off,
        title: 'No matching item',
        message: 'Try a different search term.',
      );
    }

    return GridView.builder(
      padding: AppSpacing.page,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisExtent: 92,
        crossAxisSpacing: AppSpacing.x2,
        mainAxisSpacing: AppSpacing.x2,
      ),
      itemCount: visible.length,
      itemBuilder: (context, i) => _productTile(visible[i]),
    );
  }

  Widget _productTile(Product product) {
    final bool inCart = ref
        .read(billingCartControllerProvider)
        .lines
        .any((l) => l.productId == product.id);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.x3),
      onTap: () => ref.read(billingCartControllerProvider.notifier).addProduct(product),
      borderColor: inCart ? AppColors.primary : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Row(
            children: [
              Expanded(
                child: Text(
                  Formats.money(product.price),
                  style: AppTypography.numMedium,
                ),
              ),
              if (inCart)
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.add, size: 14, color: Colors.white),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cartBar(BuildContext context) {
    final cart = ref.watch(billingCartControllerProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.x4, AppSpacing.x2, AppSpacing.x4, AppSpacing.x2),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: AppShadows.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${cart.itemCount} items', style: AppTypography.caption),
                  Text(Formats.money(cart.total), style: AppTypography.numLarge),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.x4),
            FilledButton(
              onPressed: () => _openCheckout(context),
              child: const Text('Checkout'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCheckout(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => const CheckoutSheet(),
    );
  }
}
