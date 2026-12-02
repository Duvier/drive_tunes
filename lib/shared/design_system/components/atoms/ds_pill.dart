import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_effects.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Pill / chip seleccionable.
class DSPill extends StatelessWidget {
  const DSPill({
    required this.label,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? DSColors.primary : DSColors.elevated,
          borderRadius: DSRadius.pill,
          boxShadow: selected ? DSEffects.primaryGlow : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: DSRadius.pill,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DSSpacing.md,
                vertical: DSSpacing.xs,
              ),
              child: Text(
                label,
                style: DSTypography.body.copyWith(
                  color: selected
                      ? DSColors.textPrimary
                      : DSColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
