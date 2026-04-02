import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 复选框组件
/// 参考 Ant Design / TDesign 规范
class YCheckbox extends StatelessWidget {
  const YCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.isDisabled = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget checkbox = GestureDetector(
      onTap: isDisabled ? null : () => onChanged?.call(!value),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: value ? YDesignTokens.primary : Colors.transparent,
          border: Border.all(
            color: value ? YDesignTokens.primary : (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
        ),
        child: value
            ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
            : null,
      ),
    );

    if (label == null) return checkbox;

    return GestureDetector(
      onTap: isDisabled ? null : () => onChanged?.call(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          checkbox,
          const SizedBox(width: 8),
          Text(
            label!,
            style: TextStyle(
              fontSize: 14,
              color: isDisabled ? YDesignTokens.textDisabled : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
            ),
          ),
        ],
      ),
    );
  }
}

/// Y-Design 单选框组件
class YRadio extends StatelessWidget {
  const YRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.label,
    this.isDisabled = false,
  });

  final dynamic value;
  final dynamic groupValue;
  final ValueChanged<dynamic>? onChanged;
  final String? label;
  final bool isDisabled;

  bool get isSelected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget radio = GestureDetector(
      onTap: isDisabled ? null : () => onChanged?.call(value),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(
            color: isSelected ? YDesignTokens.primary : (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Center(
          child: isSelected
              ? Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: YDesignTokens.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                )
              : null,
        ),
      ),
    );

    if (label == null) return radio;

    return GestureDetector(
      onTap: isDisabled ? null : () => onChanged?.call(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          radio,
          const SizedBox(width: 8),
          Text(
            label!,
            style: TextStyle(
              fontSize: 14,
              color: isDisabled ? YDesignTokens.textDisabled : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
            ),
          ),
        ],
      ),
    );
  }
}
