import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 分割线组件
/// 参考 Ant Design 规范
class YDivider extends StatelessWidget {
  const YDivider({
    super.key,
    this.text,
    this.dashed = false,
    this.margin = const EdgeInsets.symmetric(vertical: 24),
    this.thickness = 1,
    this.color,
  });

  /// 分割线中间的文本
  final String? text;

  /// 是否虚线
  final bool dashed;

  /// 外边距
  final EdgeInsetsGeometry margin;

  /// 厚度
  final double thickness;

  /// 颜色
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = color ?? (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider);

    if (text == null) {
      return Padding(
        padding: margin,
        child: Container(
          height: thickness,
          color: dividerColor,
        ),
      );
    }

    return Padding(
      padding: margin,
      child: Row(
        children: [
          Expanded(
            child: Container(height: thickness, color: dividerColor),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text!,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Container(height: thickness, color: dividerColor),
          ),
        ],
      ),
    );
  }
}
