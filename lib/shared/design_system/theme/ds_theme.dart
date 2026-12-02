import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_radius.dart';
import '../tokens/ds_typography.dart';

/// Tema oscuro de DriveTunes.
abstract final class DSTheme {
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: DSColors.primary,
      onPrimary: DSColors.textPrimary,
      secondary: DSColors.glow,
      onSecondary: DSColors.textPrimary,
      surface: DSColors.surface,
      onSurface: DSColors.textPrimary,
      error: DSColors.error,
      onError: DSColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: DSColors.canvas,
      canvasColor: DSColors.canvas,
      fontFamily: DSTypography.sansFamily,
      splashFactory: InkRipple.splashFactory,
      splashColor: DSColors.glow.withValues(alpha: 0.12),
      highlightColor: Colors.transparent,
      textTheme: TextTheme(
        displayLarge: DSTypography.h1,
        displayMedium: DSTypography.h1,
        displaySmall: DSTypography.h2,
        headlineLarge: DSTypography.h1,
        headlineMedium: DSTypography.h2,
        headlineSmall: DSTypography.modalTitle,
        titleLarge: DSTypography.h2,
        titleMedium: DSTypography.bodyStrong,
        titleSmall: DSTypography.bodyStrong,
        bodyLarge: DSTypography.bodyLarge,
        bodyMedium: DSTypography.body,
        bodySmall: DSTypography.caption,
        labelLarge: DSTypography.button,
        labelMedium: DSTypography.caption,
        labelSmall: DSTypography.nav,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: DSColors.surface,
        foregroundColor: DSColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: DSTypography.h2,
      ),
      cardTheme: const CardThemeData(
        color: DSColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: DSRadius.card),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: DSColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: DSRadius.modal),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: DSColors.surface,
        selectedItemColor: DSColors.glow,
        unselectedItemColor: DSColors.textMuted,
        selectedLabelStyle: DSTypography.nav,
        unselectedLabelStyle: DSTypography.nav,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: DSColors.elevated,
        thickness: 1,
      ),
      iconTheme: const IconThemeData(color: DSColors.textPrimary),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DSColors.glow,
        linearTrackColor: DSColors.elevated,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: DSColors.glow,
        selectionColor: DSColors.primary.withValues(alpha: 0.4),
        selectionHandleColor: DSColors.glow,
      ),
    );
  }
}
