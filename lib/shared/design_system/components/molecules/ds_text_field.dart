import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_effects.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';
import '../atoms/ds_inline_error.dart';

/// Campo de texto con borde de error #F43F5E y mensaje inline.
class DSTextField extends StatelessWidget {
  const DSTextField({
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.onChanged,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    super.key,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;

  bool get _hasError => errorText != null && errorText!.isNotEmpty;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: DSRadius.button,
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: DSTypography.caption),
          const SizedBox(height: DSSpacing.xs),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: DSRadius.button,
            boxShadow: _hasError ? DSEffects.errorGlow : null,
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: DSTypography.bodyLarge,
            cursorColor: DSColors.glow,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  DSTypography.bodyLarge.copyWith(color: DSColors.textMuted),
              prefixIcon: prefixIcon == null
                  ? null
                  : Icon(prefixIcon, color: DSColors.textSecondary),
              filled: true,
              fillColor: DSColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DSSpacing.md,
                vertical: DSSpacing.md,
              ),
              enabledBorder: _border(
                _hasError ? DSColors.error : DSColors.elevated,
              ),
              focusedBorder: _border(
                _hasError ? DSColors.error : DSColors.glow,
              ),
              border: _border(DSColors.elevated),
            ),
          ),
        ),
        if (_hasError) ...[
          const SizedBox(height: DSSpacing.xs),
          DSInlineError(message: errorText!),
        ],
      ],
    );
  }
}
