import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_radius.dart';
import '../../tokens/ds_spacing.dart';
import '../../tokens/ds_typography.dart';

/// Control segmentado con pestaña activa #5A5A60.
class DSSegmentedControl<T> extends StatelessWidget {
  const DSSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// Valor -> etiqueta, en orden de aparición.
  final Map<T, String> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DSSpacing.xxs),
      decoration: const BoxDecoration(
        color: DSColors.surface,
        borderRadius: DSRadius.pill,
      ),
      child: Row(
        children: [
          for (final entry in segments.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: entry.key == selected,
                label: entry.value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(
                      minHeight: DSSpacing.minTouchTarget - DSSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: entry.key == selected
                          ? DSColors.activeTab
                          : Colors.transparent,
                      borderRadius: DSRadius.pill,
                    ),
                    child: Text(
                      entry.value,
                      style: DSTypography.bodyStrong.copyWith(
                        color: entry.key == selected
                            ? DSColors.textPrimary
                            : DSColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
