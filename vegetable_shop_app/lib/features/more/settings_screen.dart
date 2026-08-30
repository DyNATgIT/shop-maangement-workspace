import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/shop_settings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _owner = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _upi = TextEditingController();
  final _footer = TextEditingController();
  bool _printHindi = true;
  bool _showUpi = false;
  String _receiptSize = '80mm';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ShopSettings s = await ref.read(settingsRepositoryProvider).get();
    if (!mounted) return;
    setState(() {
      _name.text = s.name;
      _owner.text = s.owner;
      _address.text = s.address;
      _phone.text = s.phone;
      _upi.text = s.upiId;
      _footer.text = s.receiptFooter;
      _printHindi = s.printHindi;
      _showUpi = s.showUpiOnReceipt;
      _receiptSize = s.receiptSize;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _owner.dispose();
    _address.dispose();
    _phone.dispose();
    _upi.dispose();
    _footer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop settings')),
      body: SingleChildScrollView(
        padding: AppSpacing.page,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('The details here appear on every receipt and bill.',
                  style: AppTypography.bodyMedium),
              const SizedBox(height: AppSpacing.x4),
              TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Shop name')),
              const SizedBox(height: AppSpacing.x3),
              TextFormField(controller: _owner, decoration: const InputDecoration(labelText: 'Owner name')),
              const SizedBox(height: AppSpacing.x3),
              TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Address')),
              const SizedBox(height: AppSpacing.x3),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              const SizedBox(height: AppSpacing.x4),
              const Text('Receipt', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.x2),
              Wrap(
                spacing: AppSpacing.x2,
                children: <String>['80mm', '58mm']
                    .map((size) => ChoiceChip(
                          label: Text(size),
                          selected: _receiptSize == size,
                          onSelected: (_) => setState(() => _receiptSize = size),
                        ))
                    .toList(),
              ),
              const SizedBox(height: AppSpacing.x3),
              TextFormField(controller: _upi, decoration: const InputDecoration(labelText: 'UPI ID')),
              const SizedBox(height: AppSpacing.x2),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show UPI on receipt'),
                value: _showUpi,
                onChanged: (v) => setState(() => _showUpi = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Print Hindi on receipt'),
                value: _printHindi,
                onChanged: (v) => setState(() => _printHindi = v),
              ),
              const SizedBox(height: AppSpacing.x3),
              TextFormField(controller: _footer, decoration: const InputDecoration(labelText: 'Receipt footer')),
              const SizedBox(height: AppSpacing.x4),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Saving…' : 'Save settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final existing = await ref.read(settingsRepositoryProvider).get();
      final ShopSettings updated = existing.copyWith(
        name: _name.text.trim(),
        owner: _owner.text.trim(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        upiId: _upi.text.trim(),
        receiptFooter: _footer.text.trim(),
        printHindi: _printHindi,
        showUpiOnReceipt: _showUpi,
        receiptSize: _receiptSize,
        updatedAt: nowMillis(),
      );
      await ref.read(settingsRepositoryProvider).save(updated);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    }
  }
}
