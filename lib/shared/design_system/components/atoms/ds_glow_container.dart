import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_effects.dart';

/// Contenedor con glow para controles activos.
class DSGlowContainer extends StatelessWidget {
  const DSGlowContainer({
    required this.child,
    this.active = true,
    this.shape = BoxShape.rectangle,
    this.borderRadius,
    this.color,
    this.glowColor = DSColors.glow,
    super.key,
  });

  final Widget child;
  final bool active;
  final BoxShape shape;
  final BorderRadius? borderRadius;
  final Color? color;
  final Color glowColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: shape,
        borderRadius: shape == BoxShape.circle ? null : borderRadius,
        boxShadow: active ? DSEffects.glowOf(glowColor) : null,
      ),
      child: child,
    );
  }
}
