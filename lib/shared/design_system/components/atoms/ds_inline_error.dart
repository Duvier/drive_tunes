import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Mensaje de error inline: 12px en #FB7185 con icono.
class DSInlineError extends StatelessWidget {
  const DSInlineError({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline,
              size: 16,
              color: DSColors.errorText,
            ),
          ),
          const SizedBox(width: DSSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: DSTypography.caption.copyWith(color: DSColors.errorText),
            ),
          ),
        ],
      ),
    );
  }
}
