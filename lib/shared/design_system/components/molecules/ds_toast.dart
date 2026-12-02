import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_effects.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';
import '../atoms/ds_semantic_icon.dart';

/// Toast flotante: fondo #1E1E22 con blur(12), borde semántico al 30%.
class DSToast extends StatelessWidget {
  const DSToast({
    required this.message,
    this.type = DSSemantic.info,
    super.key,
  });

  final String message;
  final DSSemantic type;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: ClipRRect(
        borderRadius: DSRadius.card,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: DSEffects.toastBlur,
            sigmaY: DSEffects.toastBlur,
          ),
          child: Container(
            padding: const EdgeInsets.all(DSSpacing.md),
            decoration: BoxDecoration(
              color: DSColors.surface.withValues(alpha: 0.92),
              borderRadius: DSRadius.card,
              border: Border.all(color: DSColors.semanticBorder(type)),
            ),
            child: Row(
              children: [
                DSSemanticIcon(type: type, glow: true),
                const SizedBox(width: DSSpacing.sm),
                Expanded(child: Text(message, style: DSTypography.body)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

OverlayEntry? _activeToast;
Timer? _toastTimer;

/// Muestra un [DSToast] sobre la barra inferior / mini-player.
///
/// [bottomOffset] es la altura a reservar (nav + mini-player).
void showDSToast(
  BuildContext context, {
  required String message,
  DSSemantic type = DSSemantic.info,
  double bottomOffset = 88,
  Duration duration = const Duration(seconds: 3),
}) {
  _toastTimer?.cancel();
  _activeToast?.remove();

  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: DSSpacing.screenPaddingCompact,
      right: DSSpacing.screenPaddingCompact,
      bottom: bottomOffset + MediaQuery.of(context).padding.bottom,
      child: Material(
        type: MaterialType.transparency,
        child: DSToast(message: message, type: type),
      ),
    ),
  );
  _activeToast = entry;
  overlay.insert(entry);
  _toastTimer = Timer(duration, () {
    if (_activeToast == entry) {
      entry.remove();
      _activeToast = null;
    }
  });
}
