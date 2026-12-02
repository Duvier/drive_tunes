import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_effects.dart';

/// Icono por defecto de cada estado semántico, con glow opcional.
class DSSemanticIcon extends StatelessWidget {
  const DSSemanticIcon({
    required this.type,
    this.size = 20,
    this.glow = false,
    super.key,
  });

  final DSSemantic type;
  final double size;
  final bool glow;

  static IconData iconFor(DSSemantic type) => switch (type) {
        DSSemantic.error => Icons.error_outline,
        DSSemantic.warning => Icons.warning_amber_rounded,
        DSSemantic.success => Icons.check_circle_outline,
        DSSemantic.info => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final color = DSColors.semantic(type);
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: glow ? DSEffects.glowOf(color, opacity: 0.5) : null,
      ),
      child: Icon(iconFor(type), size: size, color: color),
    );
  }
}
