import 'package:flutter/material.dart';

/// Soft, low-opacity shadows tuned for the Fresh & Natural palette.
class AppShadows {
  AppShadows._();

  /// Card-level shadow — gentle and diffuse.
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(
      color: Color(0x141B4332),
      blurRadius: 24,
      offset: Offset(0, 8),
      spreadRadius: -6,
    ),
  ];

  /// Floating action / sheet level shadow.
  static const List<BoxShadow> sheet = <BoxShadow>[
    BoxShadow(
      color: Color(0x241B4332),
      blurRadius: 40,
      offset: Offset(0, 16),
      spreadRadius: -10,
    ),
  ];
}
