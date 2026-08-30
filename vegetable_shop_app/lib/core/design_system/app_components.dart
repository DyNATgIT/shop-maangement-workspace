import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_shadows.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// A consistent surface container. The primary building block of every screen.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.x4),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor ?? AppColors.border, width: 1),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// A titled section header used above a group of content.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.onAction,
    this.actionLabel = 'See all',
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title, style: AppTypography.titleMedium)),
          if (onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel, style: AppTypography.labelLarge),
            ),
        ],
      ),
    );
  }
}

/// A small labelled value tile used on dashboards.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 22, color: iconColor ?? AppColors.primary),
            const SizedBox(height: AppSpacing.x3),
          ],
          Text(
            value,
            style: AppTypography.numMedium.copyWith(color: valueColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}

/// Friendly empty state with icon + message + optional action.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.x4),
            Text(title, style: AppTypography.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...<Widget>[
              const SizedBox(height: AppSpacing.x1),
              Text(message!, style: AppTypography.bodyMedium, textAlign: TextAlign.center),
            ],
            if (action != null) ...<Widget>[
              const SizedBox(height: AppSpacing.x4),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Reusable label/value row for invoices, headers and stat lists.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({super.key, required this.label, required this.value, this.isMuted = false});

  final String label;
  final String value;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: isMuted ? AppTypography.caption : AppTypography.bodyMedium,
            ),
          ),
          const SizedBox(width: AppSpacing.x4),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: isMuted ? AppTypography.caption : AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small pill that visualises sync state (pending / syncing / synced / failed).
class SyncBadge extends StatelessWidget {
  const SyncBadge({super.key, required this.state});

  final SyncState state;

  @override
  Widget build(BuildContext context) {
    // iconColor = raw accent (graphic, ≥3:1 is fine).
    // textColor  = darkened partner so the 12px label clears the 4.5:1 floor.
    final (Color iconColor, Color textColor, String label, IconData icon) = switch (state) {
      SyncState.pending => (AppColors.warning, AppColors.warningText, 'Pending', Icons.cloud_upload_outlined),
      SyncState.syncing => (AppColors.info, AppColors.info, 'Syncing', Icons.sync),
      SyncState.synced => (AppColors.success, AppColors.success, 'Synced', Icons.cloud_done_outlined),
      SyncState.failed => (AppColors.error, AppColors.error, 'Failed', Icons.cloud_off_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2, vertical: AppSpacing.x1),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: AppSpacing.x1),
          Text(label, style: AppTypography.labelSmall.copyWith(color: textColor)),
        ],
      ),
    );
  }
}

enum SyncState { pending, syncing, synced, failed }

/// A circular busy indicator scoped to a primary color.
class AppBusyIndicator extends StatelessWidget {
  const AppBusyIndicator({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.primary),
    );
  }
}

/// A tappable list item with an icon, title, subtitle and optional trailing.
class AppListItem extends StatelessWidget {
  const AppListItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.leadingColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? leadingColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: (leadingColor ?? AppColors.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(icon, size: 20, color: leadingColor ?? AppColors.primary),
      ),
      title: Text(title, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
      subtitle: subtitle == null ? null : Text(subtitle!, style: AppTypography.caption),
      trailing: trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2, vertical: AppSpacing.x1),
    );
  }
}
