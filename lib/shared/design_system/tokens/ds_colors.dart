import 'package:flutter/material.dart';

/// Estados semánticos del sistema de diseño.
enum DSSemantic { error, warning, success, info }

/// Paleta de colores de DriveTunes.
abstract final class DSColors {
  // Superficies
  static const Color canvas = Color(0xFF121214);
  static const Color surface = Color(0xFF1E1E22);
  static const Color elevated = Color(0xFF2C2C30);
  static const Color activeTab = Color(0xFF5A5A60);

  // Acento
  static const Color primary = Color(0xFF9333EA);
  static const Color glow = Color(0xFFA855F7);
  static const Color primaryDeep = Color(0xFF6B21A8);
  static const Color primaryGradientEnd = Color(0xFF7E22CE);

  // Texto
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF636366);

  // Semánticos
  static const Color error = Color(0xFFF43F5E);
  static const Color errorDeep = Color(0xFFBE123C);
  static const Color errorText = Color(0xFFFB7185);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF22C55E);
  static const Color info = Color(0xFFA855F7);

  // Degradados
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [glow, primaryGradientEnd],
  );

  static const LinearGradient destructiveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [error, errorDeep],
  );

  static const Color backdrop = Color(0xBF000000); // rgba(0,0,0,0.75)

  /// Color base de un estado semántico.
  static Color semantic(DSSemantic type) => switch (type) {
        DSSemantic.error => error,
        DSSemantic.warning => warning,
        DSSemantic.success => success,
        DSSemantic.info => info,
      };

  /// Fondo translúcido al 12%.
  static Color semanticBackground(DSSemantic type) =>
      semantic(type).withValues(alpha: 0.12);

  /// Borde al 30%.
  static Color semanticBorder(DSSemantic type) =>
      semantic(type).withValues(alpha: 0.3);
}
