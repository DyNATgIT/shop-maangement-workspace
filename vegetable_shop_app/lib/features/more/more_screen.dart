import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/app_components.dart';
import '../../core/design_system/app_spacing.dart';
import '../../core/design_system/app_typography.dart';
import '../shared/sync_providers.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SyncBadge(state: syncState),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          _section('Operations'),
          AppCard(
            child: Column(
              children: [
                AppListItem(
                  icon: Icons.settings_outlined,
                  title: 'Shop settings',
                  subtitle: 'Receipt, UPI, language',
                  onTap: () => context.push('/more/settings'),
                ),
                AppListItem(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Purchases',
                  subtitle: 'Mandi / supplier entries',
                  onTap: () => context.push('/more/purchases'),
                ),
                AppListItem(
                  icon: Icons.assessment_outlined,
                  title: 'Reports',
                  subtitle: 'Sales, purchase & profit',
                  onTap: () => context.push('/more/reports'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          _section('Data'),
          AppCard(
            child: Column(
              children: [
                const AppListItem(
                  icon: Icons.cloud_sync_outlined,
                  title: 'Sync now',
                  subtitle: 'Push unsynced changes',
                ),
                const AppListItem(
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'Vegetable Shop Manager v1',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String label) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.x2),
        child: Text(label, style: AppTypography.titleMedium),
      );
}
