import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/entities/sale.dart';
import '../shared/sync_providers.dart';

final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) {
  final useCase = ref.watch(getDashboardSummaryUseCaseProvider);
  return useCase();
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final syncState = ref.watch(syncStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Dashboard'),
            SizedBox(height: 2),
            Text('A quick look at your shop', style: AppTypography.caption),
          ],
        ),
        actions: [Padding(padding: const EdgeInsets.only(right: 16), child: SyncBadge(state: syncState))],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardSummaryProvider),
        child: summary.when(
          loading: () => const Center(child: AppBusyIndicator(size: 32)),
          error: (err, _) => _buildError(context, err),
          data: (s) => _buildData(context, s),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, Object err) {
    return ListView(
      padding: AppSpacing.page,
      children: [
        AppEmptyState(
          icon: Icons.warning_amber_rounded,
          title: 'Could not load dashboard',
          message: '$err',
          action: ElevatedButton(onPressed: () {}, child: const Text('Retry')),
        ),
      ],
    );
  }

  Widget _buildData(BuildContext context, DashboardSummary s) {
    return ListView(
      padding: AppSpacing.page,
      children: [
        _metricGrid(s),
        const SizedBox(height: AppSpacing.x4),
        if (s.hasLowStock) _lowStock(s),
        const SizedBox(height: AppSpacing.x4),
        _recentBills(s),
      ],
    );
  }

  Widget _metricGrid(DashboardSummary s) {
    final List<MetricTile> tiles = <MetricTile>[
      MetricTile(
        label: "Today's sales",
        value: Formats.money(s.todaySales),
        icon: Icons.currency_rupee,
        valueColor: AppColors.primary,
      ),
      MetricTile(
        label: 'Bills today',
        value: '${s.todayBills}',
        icon: Icons.receipt_long_outlined,
        valueColor: AppColors.accent,
      ),
      MetricTile(
        label: 'Stock value',
        value: Formats.money(s.stockValue),
        icon: Icons.inventory_2_outlined,
        valueColor: AppColors.textSecondary,
      ),
    ];

    // 3-across on wide (tablet/landscape), 2+1 on narrow phones so values
    // never get crushed, and never clip the currency values.
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool wide = constraints.maxWidth >= 480;
        final double tileWidth = wide
            ? (constraints.maxWidth - AppSpacing.x2 * 2) / 3
            : (constraints.maxWidth - AppSpacing.x2) / 2;
        return Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: tiles
              .map(
                (tile) => SizedBox(width: tileWidth, child: tile),
              )
              .toList(),
        );
      },
    );
  }

  Widget _lowStock(DashboardSummary s) {
    return AppCard(
      color: AppColors.warning.withValues(alpha: 0.08),
      borderColor: AppColors.warning.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.warning, size: 20),
              const SizedBox(width: AppSpacing.x2),
              const Text('Low stock alert', style: AppTypography.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.x2),
          for (final p in s.lowStock.take(3))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.x1),
              child: Row(
                children: [
                  Expanded(
                    child: Text(p.name,
                        style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    Formats.qty(p.stockQty, p.unit),
                    style: AppTypography.labelLarge.copyWith(color: AppColors.warningText),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _recentBills(DashboardSummary s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(title: 'Recent bills'),
        if (s.recentBills.isEmpty)
          const AppCard(
            child: AppEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No sales yet',
              message: 'Create your first bill from the Billing tab.',
            ),
          )
        else
          AppCard(
            child: Column(
              children: [
                for (final bill in s.recentBills)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Center(
                        child: Text(
                          Formats.time(bill.createdAt),
                          style: AppTypography.labelSmall.copyWith(color: AppColors.primary),
                        ),
                      ),
                    ),
                    title: Text(
                      bill.customerName.isEmpty ? 'Walk-in' : bill.customerName,
                      style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${bill.billNumber} · ${bill.paymentMode.label}',
                        style: AppTypography.caption),
                    trailing: Text(
                      Formats.money(bill.total),
                      style: AppTypography.numMedium,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
