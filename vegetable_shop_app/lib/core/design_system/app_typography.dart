import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale for the Fresh & Natural design.
///
/// Inter is the intended family (falling back to the platform sans). We keep
/// to an 8px-ish rhythm and a clear hierarchy so numbers read fast at a glance.
class AppTypography {
  AppTypography._();

  static const FontWeight _regular = FontWeight.w400;
  static const FontWeight _medium = FontWeight.w500;
  static const FontWeight _semibold = FontWeight.w600;
  static const FontWeight _bold = FontWeight.w700;

  /// Large headers (screen titles): 26
  static const TextStyle displayLarge = TextStyle(
    fontSize: 26,
    height: 1.2,
    fontWeight: _bold,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  /// Section headers: 20
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    height: 1.25,
    fontWeight: _bold,
    color: AppColors.textPrimary,
  );

  /// Card / block titles: 16
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    height: 1.3,
    fontWeight: _semibold,
    color: AppColors.textPrimary,
  );

  /// Body: 15
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 15,
    height: 1.4,
    fontWeight: _regular,
    color: AppColors.textPrimary,
  );

  /// Secondary body: 14
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: _regular,
    color: AppColors.textPrimary,
  );

  /// Labels / buttons: 13
  static const TextStyle labelLarge = TextStyle(
    fontSize: 13,
    height: 1.2,
    fontWeight: _semibold,
    color: AppColors.textPrimary,
  );

  /// Little captions: 12
  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    height: 1.2,
    fontWeight: _medium,
    color: AppColors.textSecondary,
  );

  /// Numeric emphasis used for prices / quantities.
  static const TextStyle numLarge = TextStyle(
    fontSize: 28,
    height: 1.1,
    fontWeight: _bold,
    letterSpacing: -0.5,
    color: AppColors.textPrimary,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static const TextStyle numMedium = TextStyle(
    fontSize: 18,
    height: 1.2,
    fontWeight: _bold,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  /// Muted secondary text.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 1.4,
    fontWeight: _regular,
    color: AppColors.textSecondary,
  );
}

/// Material `TextTheme` bridging the design tokens above.
TextTheme buildAppTextTheme() {
  const base = TextStyle(fontFamily: 'sans');
  return const TextTheme(
    displayLarge: AppTypography.displayLarge,
    titleLarge: AppTypography.titleLarge,
    titleMedium: AppTypography.titleMedium,
    bodyLarge: AppTypography.bodyLarge,
    bodyMedium: AppTypography.bodyMedium,
    labelLarge: AppTypography.labelLarge,
    labelSmall: AppTypography.labelSmall,
  ).apply(bodyColor: base.color, displayColor: base.color);
}
