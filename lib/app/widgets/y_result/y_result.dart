import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 结果页组件
/// 用于展示操作结果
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
