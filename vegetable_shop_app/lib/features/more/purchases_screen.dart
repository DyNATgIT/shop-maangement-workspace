import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/format.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/purchase.dart';

class PurchasesScreen extends ConsumerWidget {
  const PurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchases = ref.watch(recentPurchasesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchases'),
        actions: [
          IconButton(
            tooltip: 'Add purchase',
            icon: const Icon(Icons.add),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => const _PurchaseForm(),
            ),
          ),
        ],
      ),
      body: purchases.when(
        loading: () => const Center(child: AppBusyIndicator(size: 32)),
        error: (e, _) => AppEmptyState(icon: Icons.error_outline, title: 'Error', message: '$e'),
        data: (list) => list.isEmpty
            ? const AppEmptyState(
                icon: Icons.shopping_cart_outlined,
                title: 'No purchases yet',
                message: 'Record mandi purchases to track cost & stock.',
              )
            : ListView.separated(
                padding: AppSpacing.page,
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.x2),
                itemBuilder: (context, i) => _PurchaseTile(list[i]),
              ),
      ),
    );
  }
}

class _PurchaseTile extends StatelessWidget {
  const _PurchaseTile(this.p);
  final Purchase p;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.shopping_bag_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.productName, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  '${Formats.qty(p.qty, p.unit)} @ ${Formats.money(p.rate)} · ${p.supplierName.isEmpty ? 'supplier' : p.supplierName}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Text(Formats.money(p.total), style: AppTypography.numMedium),
        ],
      ),
    );
  }
}

class _PurchaseForm extends ConsumerStatefulWidget {
  const _PurchaseForm();

  @override
  ConsumerState<_PurchaseForm> createState() => _PurchaseFormState();
}

class _PurchaseFormState extends ConsumerState<_PurchaseForm> {
  final _name = TextEditingController();
  final _qty = TextEditingController();
  final _rate = TextEditingController();
  final _supplier = TextEditingController();
  String _unit = 'kg';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _rate.dispose();
    _supplier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Record purchase', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.x4),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Item name')),
              const SizedBox(height: AppSpacing.x3),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _qty,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Quantity'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x3),
                  DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: <String>['kg', 'g', 'piece', 'dozen', 'bunch', 'crate']
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) => setState(() => _unit = v ?? 'kg'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x3),
              TextField(
                controller: _rate,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Rate per unit (₹)'),
              ),
              const SizedBox(height: AppSpacing.x3),
              TextField(controller: _supplier, decoration: const InputDecoration(labelText: 'Supplier')),
              const SizedBox(height: AppSpacing.x4),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Saving…' : 'Save purchase'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final double qty = double.tryParse(_qty.text) ?? 0;
    final double rate = double.tryParse(_rate.text) ?? 0;
    if (_name.text.trim().isEmpty || qty <= 0 || rate < 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fill in the item, qty and rate.')));
      return;
    }
    setState(() => _busy = true);
    try {
      final int now = nowMillis();
      final Purchase purchase = Purchase(
        id: uuidV4(),
        productName: _name.text.trim(),
        unit: _unit,
        qty: qty,
        rate: rate,
        total: qty * rate,
        supplierName: _supplier.text.trim(),
        purchaseDate: now,
        createdAt: now,
        updatedAt: now,
      );
      await ref.read(recordPurchaseUseCaseProvider)(purchase);
      ref.read(backgroundSyncProvider).trigger();
      if (!mounted) return;
      Navigator.pop(context);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    }
  }
}
