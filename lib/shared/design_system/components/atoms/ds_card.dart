import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';

/// Tarjeta con elevación tonal (sin sombras negras).
class DSCard extends StatelessWidget {
  const DSCard({
    required this.child,
    this.onTap,
    this.elevated = false,
    this.padding = const EdgeInsets.all(DSSpacing.md),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Usa el tono elevado (#2C2C30) en lugar de la superficie (#1E1E22).
  final bool elevated;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: elevated ? DSColors.elevated : DSColors.surface,
      borderRadius: DSRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
