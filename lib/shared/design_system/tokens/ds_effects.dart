import 'package:flutter/widgets.dart';

import 'ds_colors.dart';

/// Glow y valores de blur.
abstract final class DSEffects {
  static const double toastBlur = 12;
  static const double modalBlur = 8;

  /// box-shadow: 0 0 16px rgba(168, 85, 247, 0.4)
  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x66A855F7),
      blurRadius: 16,
    ),
  ];

  static List<BoxShadow> glowOf(Color color, {double opacity = 0.4}) => [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: 16,
        ),
      ];

  static List<BoxShadow> semanticGlow(DSSemantic type, {double opacity = 0.4}) =>
      glowOf(DSColors.semantic(type), opacity: opacity);

  static const List<BoxShadow> errorGlow = [
    BoxShadow(color: Color(0x66F43F5E), blurRadius: 16),
  ];
}
