import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';
import '../atoms/ds_semantic_icon.dart';

/// Banner de alerta de ancho completo, debajo del header.
class DSAlertBanner extends StatelessWidget {
  const DSAlertBanner({
    required this.message,
    this.type = DSSemantic.info,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final DSSemantic type;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final color = DSColors.semantic(type);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: DSSpacing.screenPaddingCompact,
          vertical: DSSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: DSColors.semanticBackground(type),
          border: Border.all(color: color),
        ),
        child: Row(
          children: [
            DSSemanticIcon(type: type, glow: true),
            const SizedBox(width: DSSpacing.sm),
            Expanded(child: Text(message, style: DSTypography.body)),
            if (actionLabel != null) ...[
              const SizedBox(width: DSSpacing.sm),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: color,
                  minimumSize: const Size(48, 48),
                ),
                child: Text(
                  actionLabel!,
                  style: DSTypography.bodyStrong.copyWith(color: color),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
