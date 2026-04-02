import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

enum YTextType { body, secondary, success, warning, error, primary }

/// Y-Design 统一文本组件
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
