import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/product.dart';

class ProductFormSheet extends ConsumerStatefulWidget {
  const ProductFormSheet({super.key, this.initial});
  final Product? initial;

  @override
  ConsumerState<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends ConsumerState<ProductFormSheet> {
  static const List<String> _units = <String>['kg', 'g', 'piece', 'dozen', 'bunch', 'crate'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _hindi;
  late final TextEditingController _price;
  late final TextEditingController _purchase;
  late final TextEditingController _stock;
  late final TextEditingController _low;
  late String _unit;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final Product? p = widget.initial;
    _name = TextEditingController(text: p?.name ?? '');
    _hindi = TextEditingController(text: p?.nameHindi ?? '');
    _price = TextEditingController(text: p == null ? '' : p.price.toString());
    _purchase = TextEditingController(text: p == null ? '' : (p.purchasePrice ?? 0).toString());
    _stock = TextEditingController(text: p == null ? '0' : p.stockQty.toString());
    _low = TextEditingController(text: p == null ? '5' : p.lowStockThreshold.toString());
    _unit = p?.unit ?? 'kg';
  }

  @override
  void dispose() {
    _name.dispose();
    _hindi.dispose();
    _price.dispose();
    _purchase.dispose();
    _stock.dispose();
    _low.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.x4),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.initial == null ? 'Add item' : 'Edit item', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.x4),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Name *'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: AppSpacing.x3),
                TextFormField(
                  controller: _hindi,
                  decoration: const InputDecoration(labelText: 'Hindi name (optional)'),
                ),
                const SizedBox(height: AppSpacing.x3),
                DropdownButtonFormField<String>(
                  initialValue: _unit,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                  onChanged: (v) => setState(() => _unit = v ?? 'kg'),
                ),
                const SizedBox(height: AppSpacing.x3),
                Row(
                  children: [
                    Expanded(child: _numField(_price, 'Selling price *', require: true)),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(child: _numField(_purchase, 'Purchase price')),
                  ],
                ),
                const SizedBox(height: AppSpacing.x3),
                Row(
                  children: [
                    Expanded(child: _numField(_stock, 'Current stock')),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(child: _numField(_low, 'Low-stock alert')),
                  ],
                ),
                const SizedBox(height: AppSpacing.x4),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: Text(_busy ? 'Saving…' : 'Save item'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _numField(TextEditingController c, String label, {bool require = false}) {
    return TextFormField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: InputDecoration(labelText: label),
      validator: require ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null : null,
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final now = nowMillis();
      final Product draft = widget.initial == null
          ? Product(
              id: '',
              name: _name.text.trim(),
              nameHindi: _hindi.text.trim().isEmpty ? null : _hindi.text.trim(),
              unit: _unit,
              price: double.parse(_price.text),
              purchasePrice: double.tryParse(_purchase.text),
              stockQty: double.tryParse(_stock.text) ?? 0,
              lowStockThreshold: double.tryParse(_low.text) ?? 5,
              createdAt: now,
              updatedAt: now,
            )
          : widget.initial!.copyWith(
              name: _name.text.trim(),
              nameHindi: _hindi.text.trim().isEmpty ? null : _hindi.text.trim(),
              unit: _unit,
              price: double.parse(_price.text),
              purchasePrice: double.tryParse(_purchase.text),
              stockQty: double.tryParse(_stock.text) ?? 0,
              lowStockThreshold: double.tryParse(_low.text) ?? 5,
              updatedAt: now,
            );

      await ref.read(saveProductUseCaseProvider)(draft);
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
