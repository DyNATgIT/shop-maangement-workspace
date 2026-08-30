import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/dashboard_summary.dart';

final _reportsStateProvider = FutureProvider<(DashboardSummary, double)>((ref) async {
  final summary = await ref.watch(getDashboardSummaryUseCaseProvider)();
  final purchases = await ref.watch(purchaseRepositoryProvider).getByDay(DateTime.now());
  final purchaseTotal = purchases.fold<double>(0, (s, p) => s + p.total);
  return (summary, purchaseTotal);
});

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(_reportsStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(_reportsStateProvider),
        child: state.when(
          loading: () => const Center(child: AppBusyIndicator(size: 32)),
          error: (e, _) => AppEmptyState(icon: Icons.error_outline, title: 'Error', message: '$e'),
          data: (d) => _content(context, d.$1, d.$2),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, DashboardSummary s, double purchaseTotal) {
    final double profit = s.todaySales - purchaseTotal;
    return ListView(
      padding: AppSpacing.page,
      children: [
        const AppSectionHeader(title: 'Today'),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                label: 'Sales',
                value: Formats.money(s.todaySales),
                icon: Icons.trending_up,
                valueColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            Expanded(
              child: MetricTile(
                label: 'Purchases',
                value: Formats.money(purchaseTotal),
                icon: Icons.shopping_bag_outlined,
                valueColor: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x2),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Estimated gross profit', style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.x2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Profit', style: AppTypography.bodyLarge),
                  Text(Formats.money(profit),
                      style: AppTypography.numLarge.copyWith(
                          color: profit >= 0 ? AppColors.success : AppColors.error)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Detailed product & date-range reports', style: AppTypography.titleMedium),
              SizedBox(height: AppSpacing.x2),
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.x2),
                child: Text(
                  'Coming in a future phase: top-selling items, bill-wise sales, '
                  'wastage, and full CSV export.',
                  style: AppTypography.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
