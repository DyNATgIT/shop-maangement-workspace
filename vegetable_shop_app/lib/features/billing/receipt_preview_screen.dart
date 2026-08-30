import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/printer/printer_service.dart';
import '../../core/printer/receipt.dart';

class ReceiptPreviewScreen extends ConsumerStatefulWidget {
  const ReceiptPreviewScreen({
    super.key,
    required this.receipt,
    required this.result,
  });

  final Receipt receipt;
  final PrintResult result;

  @override
  ConsumerState<ReceiptPreviewScreen> createState() => _ReceiptPreviewScreenState();
}

class _ReceiptPreviewScreenState extends ConsumerState<ReceiptPreviewScreen> {
  bool _printing = false;

  Future<void> _printAgain() async {
    setState(() => _printing = true);
    final result = await ref.read(printerServiceProvider).printReceipt(widget.receipt);
    if (!mounted) return;
    setState(() => _printing = false);
    final msg = switch (result) {
      PrintSuccess(:final printer) => 'Printed on ${printer.name}',
      PrintFallback(:final reason) => 'Print failed ($reason). Image saved.',
      PrintFailure(:final message) => message,
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final PrintResult result = widget.result;
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt')),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          if (result is PrintFallback && File(result.imagePath).existsSync())
            _imagePreview(File(result.imagePath))
          else
            _textPreview(),
          const SizedBox(height: AppSpacing.x6),
          FilledButton.icon(
            onPressed: _printing ? null : _printAgain,
            icon: _printing
                ? const AppBusyIndicator(size: 18)
                : const Icon(Icons.print_outlined),
            label: Text(_printing ? 'Printing…' : 'Print (one-tap)'),
          ),
        ],
      ),
    );
  }

  Widget _textPreview() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: widget.receipt.lines
            .map(
              (l) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  l.text,
                  textAlign: l.align == ReceiptAlign.center ? TextAlign.center : TextAlign.left,
                  style: l.style == ReceiptStyle.title
                      ? AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w800)
                      : AppTypography.bodyMedium,
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _imagePreview(File file) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Image.file(file, fit: BoxFit.contain),
      ),
    );
  }
}
