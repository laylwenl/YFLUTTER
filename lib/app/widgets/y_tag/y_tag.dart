import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

enum YTagSize { small, medium, large }

/// Y-Design 标签组件
class YTag extends StatelessWidget {
  const YTag(
    this.text, {
    super.key,
    this.type = YAlertType.info,
    this.size = YTagSize.medium,
    this.isOutline = false,
  });

  final String text;
  final YAlertType type;
  final YTagSize size;
  final bool isOutline;

  @override
  Widget build(BuildContext context) {
    Color color = YDesignTokens.primary;
    Color bgColor = YDesignTokens.primaryLight;

    switch (type) {
      case YAlertType.info:
        color = YDesignTokens.primary;
        bgColor = YDesignTokens.primaryLight;
        break;
      case YAlertType.success:
        color = YDesignTokens.success;
        bgColor = YDesignTokens.successLight;
        break;
      case YAlertType.warning:
        color = YDesignTokens.warning;
        bgColor = YDesignTokens.warningLight;
        break;
      case YAlertType.error:
        color = YDesignTokens.error;
        bgColor = YDesignTokens.errorLight;
        break;
    }

    final double vPadding = size == YTagSize.small ? 2 : (size == YTagSize.large ? 6 : 4);
    final double hPadding = size == YTagSize.small ? 4 : (size == YTagSize.large ? 10 : 8);
    final double fontSize = size == YTagSize.small ? 10 : 12;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding),
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : bgColor,
        borderRadius: BorderRadius.circular(YDesignTokens.radiusXS),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
