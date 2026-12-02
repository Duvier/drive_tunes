import 'package:flutter/painting.dart';

import 'ds_colors.dart';

/// Tipografía: Playfair Display (display) e Inter (UI).
abstract final class DSTypography {
  static const String serifFamily = 'PlayfairDisplay';
  static const String sansFamily = 'Inter';

  static TextStyle _serif(double size, double height) => TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        height: height,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation.weight(700)],
        color: DSColors.textPrimary,
      );

  static TextStyle _sans(
    double size,
    double height, {
    int weight = 400,
    Color color = DSColors.textPrimary,
    double letterSpacing = 0,
  }) =>
      TextStyle(
        fontFamily: sansFamily,
        fontSize: size,
        height: height,
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        fontVariations: [FontVariation.weight(weight.toDouble())],
        letterSpacing: letterSpacing,
        color: color,
      );

  // Display (serif)
  static final TextStyle h1 = _serif(30, 1.2);
  static final TextStyle h2 = _serif(24, 1.25);
  static final TextStyle modalTitle = _serif(22, 1.25);

  // UI (sans)
  static final TextStyle bodyLarge = _sans(16, 1.5);
  static final TextStyle body = _sans(14, 1.5);
  static final TextStyle bodyStrong = _sans(14, 1.5, weight: 600);
  static final TextStyle button = _sans(16, 1.25, weight: 700);
  static final TextStyle caption =
      _sans(12, 1.35, color: DSColors.textSecondary);
  static final TextStyle nav = _sans(11, 1.3, weight: 500);
}
