import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';
import '../../tokens/ds_effects.dart';
import '../../tokens/ds_spacing.dart';

/// Radio: activo #9333EA con punto blanco y glow.
class DSRadio<T> extends StatelessWidget {
  const DSRadio({
    required this.value,
    required this.groupValue,
    required this.onChanged,
    super.key,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;

  bool get _selected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: _selected,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(value) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: SizedBox(
            width: DSSpacing.minTouchTarget,
            height: DSSpacing.minTouchTarget,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _selected ? DSColors.primary : Colors.transparent,
                  border: Border.all(
                    color: _selected ? DSColors.primary : DSColors.textMuted,
                    width: 2,
                  ),
                  boxShadow: _selected ? DSEffects.primaryGlow : null,
                ),
                child: _selected
                    ? const DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(width: 10, height: 10),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
