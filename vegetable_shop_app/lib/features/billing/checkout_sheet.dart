import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/printer/printer_service.dart';
import '../../core/printer/receipt.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/sale.dart';
import 'billing_cart.dart';
import 'receipt_preview_screen.dart';

class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({super.key});

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  final TextEditingController _discount = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _discount.addListener(
      () => ref
          .read(billingCartControllerProvider.notifier)
          .setDiscount(double.tryParse(_discount.text) ?? 0),
    );
  }

  @override
  void dispose() {
    _discount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(billingCartControllerProvider);
    final double bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 1.0,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.x4, AppSpacing.x4, AppSpacing.x4, AppSpacing.x6),
          children: [
            _header(),
            const SizedBox(height: AppSpacing.x4),
            _items(cart),
            const Divider(height: AppSpacing.x4),
            _paymentMode(cart),
            const SizedBox(height: AppSpacing.x4),
            _customer(cart),
            const SizedBox(height: AppSpacing.x4),
            _discountField(cart),
            const SizedBox(height: AppSpacing.x4),
            _totals(cart),
            const SizedBox(height: AppSpacing.x4),
            FilledButton.icon(
              onPressed: _busy ? null : _complete,
              icon: _busy
                  ? const AppBusyIndicator(size: 18)
                  : const Icon(Icons.print_outlined),
              label: Text(_busy ? 'Saving…' : 'Complete & Print'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Row(
        children: [
          Expanded(child: Text('Checkout', style: AppTypography.titleLarge)),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      );

  Widget _items(BillingCartState cart) {
    return Column(
      children: [
        for (int i = 0; i < cart.lines.length; i++)
          Row(
            children: [
              Expanded(
                child: Text(cart.lines[i].name, style: AppTypography.bodyLarge),
              ),
              Text(
                '${Formats.qty(cart.lines[i].qty, cart.lines[i].unit)} × ${Formats.money(cart.lines[i].price)}',
                style: AppTypography.caption,
              ),
              const SizedBox(width: AppSpacing.x3),
              Text(Formats.money(cart.lines[i].lineTotal), style: AppTypography.bodyLarge),
            ],
          ),
      ],
    );
  }

  Widget _paymentMode(BillingCartState cart) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment mode', style: AppTypography.titleMedium),
        const SizedBox(height: AppSpacing.x2),
        Wrap(
          spacing: AppSpacing.x2,
          children: PaymentMode.values
              .map((m) => ChoiceChip(
                    label: Text(m.label),
                    selected: cart.paymentMode == m,
                    onSelected: (_) =>
                        ref.read(billingCartControllerProvider.notifier).setPaymentMode(m),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _customer(BillingCartState cart) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Customer', style: AppTypography.labelSmall),
                Text(
                  cart.customerName.isEmpty ? 'Walk-in' : cart.customerName,
                  style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          TextButton(onPressed: _pickCustomer, child: const Text('Change')),
        ],
      ),
    );
  }

  Future<void> _pickCustomer() async {
    final customers = await ref.read(customerRepositoryProvider).getActive();
    if (!mounted) return;
    final result = await showModalBottomSheet<CustomerSelection>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.x4),
          children: [
            const Text('Choose customer', style: AppTypography.titleMedium),
            ListTile(
              title: const Text('Walk-in'),
              onTap: () => Navigator.pop(ctx, const CustomerSelection(null, '')),
            ),
            for (final c in customers)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(c.name),
                subtitle: c.phone == null ? null : Text(c.phone!),
                onTap: () => Navigator.pop(ctx, CustomerSelection(c.id, c.name)),
              ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      ref.read(billingCartControllerProvider.notifier).setCustomer(result.id, result.name);
    }
  }

  Widget _discountField(BillingCartState cart) {
    return TextField(
      controller: _discount,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: const InputDecoration(
        labelText: 'Discount (₹)',
        prefixIcon: Icon(Icons.percent),
      ),
    );
  }

  Widget _totals(BillingCartState cart) {
    return Column(
      children: [
        LabelValueRow(label: 'Subtotal', value: Formats.money(cart.subtotal)),
        if (cart.discountClamped > 0)
          LabelValueRow(label: 'Discount', value: '-${Formats.money(cart.discountClamped)}'),
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total', style: AppTypography.titleMedium),
            Text(Formats.money(cart.total), style: AppTypography.numLarge),
          ],
        ),
      ],
    );
  }

  Future<void> _complete() async {
    setState(() => _busy = true);
    try {
      // 1. Persist the sale locally (offline-first).
      final Sale sale = await ref
          .read(createSaleUseCaseProvider)(ref.read(billingCartControllerProvider.notifier).toSale());
      ref.read(billingCartControllerProvider.notifier).clear();
      ref.read(backgroundSyncProvider).trigger();

      // 2. Resolve receipt + settings.
      final settings = await ref.read(settingsRepositoryProvider).get();
      final receipt = Receipt.create(settings: settings, sale: sale);

      // 3. One-tap print (with live feedback + image fallback).
      final result = await ref.read(printerServiceProvider).printReceipt(receipt);

      if (!mounted) return;
      final NavigatorState nav = Navigator.of(context);
      nav.pop(); // close the sheet

      switch (result) {
        case PrintSuccess(:final printer):
          _toast('Printed on ${printer.name}');
        case PrintFallback():
          _toast('Print failed. Receipt image saved.');
        case PrintFailure(:final message):
          _toast(message);
      }
      nav.push(MaterialPageRoute<void>(
        builder: (_) => ReceiptPreviewScreen(receipt: receipt, result: result),
      ));
    } on Object catch (e) {
      if (mounted) {
        _toast('Could not complete the bill: $e');
        setState(() => _busy = false);
      }
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class CustomerSelection {
  const CustomerSelection(this.id, this.name);
  final String? id;
  final String name;
}
