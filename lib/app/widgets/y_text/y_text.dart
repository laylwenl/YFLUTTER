import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

enum YTextType { body, secondary, success, warning, error, primary }

/// Y-Design 统一文本组件
/// 参考 Ant Design 规范
class YText extends StatelessWidget {
  const YText(
    this.text, {
    super.key,
    this.type = YTextType.body,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String text;
  final YTextType type;
  final double? fontSize;
  final FontWeight? fontWeight;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color color;
    switch (type) {
      case YTextType.body:
        color = isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody;
        break;
      case YTextType.secondary:
        color = isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary;
        break;
      case YTextType.success:
        color = YDesignTokens.success;
        break;
      case YTextType.warning:
        color = YDesignTokens.warning;
        break;
      case YTextType.error:
        color = YDesignTokens.error;
        break;
      case YTextType.primary:
        color = YDesignTokens.primary;
        break;
    }

    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        color: color,
        fontSize: fontSize ?? YDesignTokens.fontBase,
        fontWeight: fontWeight ?? FontWeight.normal,
      ),
    );
  }
}

/// Y-Design 链接组件
class YLink extends StatelessWidget {
  const YLink(
    this.text, {
    super.key,
    this.onTap,
    this.fontSize,
    this.color,
    this.underline = false,
  });

  final String text;
  final VoidCallback? onTap;
  final double? fontSize;
  final Color? color;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final linkColor = color ?? YDesignTokens.primary;

    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          color: linkColor,
          fontSize: fontSize ?? YDesignTokens.fontBase,
          decoration: underline ? TextDecoration.underline : TextDecoration.none,
          decorationColor: linkColor,
        ),
      ),
    );
  }
}
