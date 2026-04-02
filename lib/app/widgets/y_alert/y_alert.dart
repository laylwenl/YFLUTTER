import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 警告提示组件
/// 用于页面级的非交互反馈
class YAlert extends StatelessWidget {
  const YAlert({
    required this.message,
    super.key,
    this.description,
    this.type = YAlertType.info,
    this.showIcon = true,
  });

  final String message;
  final String? description;
  final YAlertType type;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;
    Color iconColor = YDesignTokens.primary;
    IconData iconData = Icons.info_rounded;

    switch (type) {
      case YAlertType.info:
        bgColor = YDesignTokens.primaryLight;
        borderColor = YDesignTokens.primary.withValues(alpha: 0.2);
        iconColor = YDesignTokens.primary;
        iconData = Icons.info_rounded;
        break;
      case YAlertType.success:
        bgColor = YDesignTokens.successLight;
        borderColor = YDesignTokens.success.withValues(alpha: 0.2);
        iconColor = YDesignTokens.success;
        iconData = Icons.check_circle_rounded;
        break;
      case YAlertType.warning:
        bgColor = YDesignTokens.warningLight;
        borderColor = YDesignTokens.warning.withValues(alpha: 0.2);
        iconColor = YDesignTokens.warning;
        iconData = Icons.warning_rounded;
        break;
      case YAlertType.error:
        bgColor = YDesignTokens.errorLight;
        borderColor = YDesignTokens.error.withValues(alpha: 0.2);
        iconColor = YDesignTokens.error;
        iconData = Icons.error_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(YDesignTokens.spacingM),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showIcon) ...[
            Icon(iconData, size: 20, color: iconColor),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: YDesignTokens.textBody,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    description!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: YDesignTokens.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
