import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DSColors', () {
    test('paleta base', () {
      expect(DSColors.canvas, const Color(0xFF121214));
      expect(DSColors.surface, const Color(0xFF1E1E22));
      expect(DSColors.elevated, const Color(0xFF2C2C30));
      expect(DSColors.activeTab, const Color(0xFF5A5A60));
      expect(DSColors.primary, const Color(0xFF9333EA));
      expect(DSColors.glow, const Color(0xFFA855F7));
      expect(DSColors.primaryDeep, const Color(0xFF6B21A8));
    });

    test('semánticos', () {
      expect(DSColors.semantic(DSSemantic.error), const Color(0xFFF43F5E));
      expect(DSColors.semantic(DSSemantic.warning), const Color(0xFFF59E0B));
      expect(DSColors.semantic(DSSemantic.success), const Color(0xFF22C55E));
      expect(DSColors.semantic(DSSemantic.info), const Color(0xFFA855F7));
    });

    test('fondo al 12% y borde al 30%', () {
      expect(
        DSColors.semanticBackground(DSSemantic.error).a,
        closeTo(0.12, 0.01),
      );
      expect(
        DSColors.semanticBorder(DSSemantic.error).a,
        closeTo(0.3, 0.01),
      );
    });

    test('degradados', () {
      expect(DSColors.primaryGradient.colors, [
        const Color(0xFFA855F7),
        const Color(0xFF7E22CE),
      ]);
      expect(DSColors.destructiveGradient.colors, [
        const Color(0xFFF43F5E),
        const Color(0xFFBE123C),
      ]);
    });
  });

  group('Geometría y efectos', () {
    test('radios', () {
      expect(DSRadius.cardValue, 16);
      expect(DSRadius.modalValue, 20);
      expect(DSRadius.buttonValue, 12);
      expect(DSRadius.pillValue, 9999);
    });

    test('glow primario 0 0 16px rgba(168,85,247,.4)', () {
      final shadow = DSEffects.primaryGlow.single;
      expect(shadow.blurRadius, 16);
      expect(shadow.offset, Offset.zero);
      expect(shadow.color.a, closeTo(0.4, 0.01));
    });
  });

  group('DSTypography', () {
    test('tamaños y familias', () {
      expect(DSTypography.h1.fontSize, inInclusiveRange(28, 32));
      expect(DSTypography.h2.fontSize, inInclusiveRange(22, 24));
      expect(DSTypography.h1.fontFamily, DSTypography.serifFamily);
      expect(DSTypography.body.fontFamily, DSTypography.sansFamily);
      expect(DSTypography.caption.fontSize, 12);
      expect(DSTypography.nav.fontSize, 11);
    });
  });

  test('DSTheme.dark usa el canvas', () {
    expect(DSTheme.dark.scaffoldBackgroundColor, DSColors.canvas);
    expect(DSTheme.dark.brightness, Brightness.dark);
  });
}
