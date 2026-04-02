import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 滑块组件
/// 用于数值选择
class YSlider extends StatelessWidget {
  const YSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.isDisabled = false,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderThemeData(
        activeTrackColor: YDesignTokens.primary,
        inactiveTrackColor: YDesignTokens.textDisabled,
        thumbColor: Colors.white,
        overlayColor: YDesignTokens.primary.withValues(alpha: 0.1),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, elevation: 2),
      ),
      child: Slider(
        value: value,
        onChanged: isDisabled ? null : onChanged,
        min: min,
        max: max,
      ),
    );
  }
}
