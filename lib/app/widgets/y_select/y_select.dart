import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 下拉选择组件
/// 参考 Ant Design 规范，用于展示多个选项供用户选择
class YSelect extends StatelessWidget {
  const YSelect({
    super.key,
    required this.options,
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
          hint: Text(placeholder, style: const TextStyle(color: YDesignTokens.textPlaceholder, fontSize: 16)),
          onChanged: isDisabled ? null : (v) => onChanged?.call(v!),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down_rounded, color: YDesignTokens.textPlaceholder),
          dropdownColor: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
          items: options.map((opt) => DropdownMenuItem<String>(
            value: opt,
            child: Text(opt, style: TextStyle(fontSize: 16, color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody)),
          )).toList(),
        ),
      ),
    );
  }
}

/// Y-Design 表单组件
/// 用于组合和管理数据输入组件
class YForm extends StatelessWidget {
  const YForm({
    super.key,
    required this.children,
    this.spacing = 24.0,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children.map((child) => Padding(
        padding: EdgeInsets.only(bottom: spacing),
        child: child,
      )).toList(),
    );
  }
}
