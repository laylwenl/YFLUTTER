import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 评分组件
/// 用于等级评定
class YRate extends StatelessWidget {
  const YRate({
    super.key,
    required this.value,
    this.onChanged,
    this.count = 5,
    this.isDisabled = false,
    this.size = 20.0,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final int count;
  final bool isDisabled;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final bool isSelected = index < value.floor();
        final bool isHalf = !isSelected && index < value;

        return GestureDetector(
          onTap: isDisabled ? null : () => onChanged?.call(index + 1.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              isHalf
                  ? Icons.star_half_rounded
                  : (isSelected ? Icons.star_rounded : Icons.star_outline_rounded),
              color: isSelected || isHalf ? YDesignTokens.warning : YDesignTokens.textDisabled,
              size: size,
            ),
          ),
        );
      }),
    );
  }
}
