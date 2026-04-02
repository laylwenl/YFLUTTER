import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 警告提示组件
/// 参考 Ant Design 规范，用于页面级的非交互反馈
class YAlert extends StatelessWidget {
  const YAlert({
    super.key,
    required this.message,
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
        borderColor = YDesignTokens.primary.withOpacity(0.2);
        iconColor = YDesignTokens.primary;
        iconData = Icons.info_rounded;
        break;
      case YAlertType.success:
        bgColor = YDesignTokens.successLight;
        borderColor = YDesignTokens.success.withOpacity(0.2);
        iconColor = YDesignTokens.success;
        iconData = Icons.check_circle_rounded;
        break;
      case YAlertType.warning:
        bgColor = YDesignTokens.warningLight;
        borderColor = YDesignTokens.warning.withOpacity(0.2);
        iconColor = YDesignTokens.warning;
        iconData = Icons.warning_rounded;
        break;
      case YAlertType.error:
        bgColor = YDesignTokens.errorLight;
        borderColor = YDesignTokens.error.withOpacity(0.2);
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

/// Y-Design 结果页组件
/// 参考 Ant Design 规范，用于展示操作结果
class YResult extends StatelessWidget {
  const YResult({
    super.key,
    required this.title,
    this.subTitle,
    this.icon,
    this.extra,
    this.status = YAlertType.success,
  });

  final String title;
  final String? subTitle;
  final Widget? icon;
  final Widget? extra;
  final YAlertType status;

  @override
  Widget build(BuildContext context) {
    IconData iconData = Icons.check_circle_rounded;
    Color iconColor = YDesignTokens.success;

    switch (status) {
      case YAlertType.success:
        iconData = Icons.check_circle_rounded;
        iconColor = YDesignTokens.success;
        break;
      case YAlertType.error:
        iconData = Icons.error_rounded;
        iconColor = YDesignTokens.error;
        break;
      case YAlertType.warning:
        iconData = Icons.warning_rounded;
        iconColor = YDesignTokens.warning;
        break;
      case YAlertType.info:
        iconData = Icons.info_rounded;
        iconColor = YDesignTokens.primary;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon ?? Icon(iconData, size: 72, color: iconColor),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          if (subTitle != null) ...[
            const SizedBox(height: 12),
            Text(
              subTitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: YDesignTokens.textSecondary),
            ),
          ],
          if (extra != null) ...[
            const SizedBox(height: 32),
            extra!,
          ],
        ],
      ),
    );
  }
}
