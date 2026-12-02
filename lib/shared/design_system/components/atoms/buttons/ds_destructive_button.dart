import 'package:flutter/material.dart';

import '../../../tokens/ds_colors.dart';
import '../../../tokens/ds_effects.dart';
import '_ds_button_base.dart';

/// Botón destructivo: degradado rojo, con glow opcional.
class DSDestructiveButton extends StatelessWidget {
  const DSDestructiveButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.glow = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final bool glow;

  @override
  Widget build(BuildContext context) => DSButtonBase(
        label: label,
        onPressed: onPressed,
        icon: icon,
        isLoading: isLoading,
        expand: expand,
        gradient: DSColors.destructiveGradient,
        shadows: glow ? DSEffects.errorGlow : null,
      );
}
