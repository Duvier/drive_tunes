import 'package:flutter/material.dart';

import '../../tokens/ds_colors.dart';

/// Slider: tramo activo #9333EA, pista #2C2C30, manejador blanco.
class DSSlider extends StatelessWidget {
  const DSSlider({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeEnd,
    super.key,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 4,
        activeTrackColor: DSColors.primary,
        inactiveTrackColor: DSColors.elevated,
        thumbColor: Colors.white,
        overlayColor: DSColors.glow.withValues(alpha: 0.2),
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 9,
          elevation: 0,
          pressedElevation: 0,
        ),
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      ),
    );
  }
}
