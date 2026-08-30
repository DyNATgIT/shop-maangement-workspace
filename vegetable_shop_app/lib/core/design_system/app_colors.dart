import 'package:flutter/material.dart';

/// Fresh & Natural palette (approved design direction for the app).
///
/// Forest green primary pairs with a warm orange accent against a soft
/// fresh-green background. Calm, trustworthy and visually rich without
/// sacrificing speed of comprehension.
class AppColors {
  AppColors._();

  // ── Brand ─────────────────────────────────────────────────────────────
  /// Strong Forest Green — primary actions, selected states.
  static const Color primary = Color(0xFF2E7D32);
  /// Deep forest variant for gradients / emphasis.
  static const Color primaryDark = Color(0xFF1B4332);
  static const Color onPrimary = Colors.white;

  /// Warm Orange — accent, highlights, "hot" values (discounts, alerts).
  static const Color accent = Color(0xFFE65100);
  static const Color onAccent = Colors.white;

  // ── Surfaces ──────────────────────────────────────────────────────────
  /// Soft fresh-green page background.
  static const Color background = Color(0xFFF1F8E9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFE8F5E9);

  // ── Content ───────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1B4332);
  static const Color textSecondary = Color(0xFF52796F);
  static const Color textOnSurface = Color(0xFF1B4332);

  // ── Semantic ──────────────────────────────────────────────────────────
  static const Color error = Color(0xFFC62828);
  static const Color success = Color(0xFF2D6A4F);
  static const Color warning = Color(0xFFF57C00);
  static const Color info = Color(0xFF1565C0);

  /// Contrast-safe **text** variants of the semantic accents.
  ///
  /// The pure accent hues are for icons, borders and large text (≥3:1 only).
  /// Feeding raw accents into small-body text fails the 4.5:1 floor, so these
  /// darkened partners carry any *small text* that must communicate the state.
  static const Color warningText = Color(0xFF8A4F00); // 6.05:1 on bg / 6.56:1 on white
  static const Color accentText = Color(0xFFA63A00); //  6.00:1 on bg / 6.51:1 on white

  /// Borders / dividers.
  static const Color border = Color(0xFFC8E6C9);

  /// Highlight / focus.
  static const Color highlight = Color(0xFF43A047);

  // ── Derived helpers ───────────────────────────────────────────────────
  /// A soft tinted translucent surface for chips / tags.
  static Color tintOf(Color color, {double opacity = 0.12}) =>
      color.withValues(alpha: opacity);
}
