import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 下拉选择组件
/// 用于展示多个选项供用户选择
class YSelect extends StatelessWidget {
  const YSelect({
    required this.options,
    super.key,
    this.value,
    this.onChanged,
    this.placeholder = '请选择',
    this.isDisabled = false,
  });

  final List<String> options;
  final String? value;
  final ValueChanged<String>? onChanged;
  final String placeholder;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
        border: Border.all(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
        borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(placeholder,
              style: const TextStyle(color: YDesignTokens.textPlaceholder, fontSize: 16)),
          onChanged: isDisabled ? null : (v) => onChanged?.call(v!),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down_rounded, color: YDesignTokens.textPlaceholder),
          dropdownColor: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
          items: options
              .map((opt) => DropdownMenuItem<String>(
                    value: opt,
                    child: Text(opt,
                        style: TextStyle(
                            fontSize: 16,
                            color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody)),
                  ))
              .toList(),
        ),
      ),
    );
  }
}
