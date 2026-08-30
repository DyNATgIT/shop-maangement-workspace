import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/format.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/payment.dart';

class PaymentSheet extends ConsumerStatefulWidget {
  const PaymentSheet({super.key, required this.customer});
  final Customer customer;

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  final TextEditingController _amount = TextEditingController();
  String _mode = 'cash';
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Customer c = widget.customer;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.name, style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.x1),
              Text('Balance due: ${Formats.money(c.openingBalance)}', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.x4),
              TextField(
                controller: _amount,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: const InputDecoration(labelText: 'Amount received (₹)'),
              ),
              const SizedBox(height: AppSpacing.x3),
              Wrap(
                spacing: AppSpacing.x2,
                children: <String>['cash', 'upi']
                    .map((m) => ChoiceChip(
                          label: Text(m == 'cash' ? 'Cash' : 'UPI'),
                          selected: _mode == m,
                          onSelected: (_) => setState(() => _mode = m),
                        ))
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.x4),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Saving…' : 'Record payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final double amount = double.tryParse(_amount.text) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }
    setState(() => _busy = true);
    try {
      final int now = nowMillis();
      final Payment payment = Payment(
        id: uuidV4(),
        customerId: widget.customer.id,
        amount: amount,
        mode: _mode,
        paymentDate: now,
        createdAt: now,
        updatedAt: now,
      );
      await ref.read(recordPaymentUseCaseProvider)(payment);
      ref.read(backgroundSyncProvider).trigger();
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment of ${Formats.money(amount)} recorded')),
      );
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not record: $e')));
      }
    }
  }
}
