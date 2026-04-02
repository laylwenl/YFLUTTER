import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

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
