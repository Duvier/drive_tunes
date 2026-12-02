import 'package:flutter/material.dart';

import '../../../tokens/ds_colors.dart';
import '../../../tokens/ds_effects.dart';
import '_ds_button_base.dart';

/// CTA primario: degradado morado con glow.
class DSPrimaryButton extends StatelessWidget {
  const DSPrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) => DSButtonBase(
        label: label,
        onPressed: onPressed,
        icon: icon,
        isLoading: isLoading,
        expand: expand,
        gradient: DSColors.primaryGradient,
        shadows: DSEffects.primaryGlow,
      );
}
