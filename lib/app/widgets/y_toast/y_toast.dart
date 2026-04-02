import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 轻提示组件
/// 用于轻层级的反馈
class YToast {
  YToast._();

  static void show(
    BuildContext context, {
    required String message,
    IconData? icon,
    Duration duration = const Duration(seconds: 2),
  }) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: (isDark ? YDesignTokens.darkCard : YDesignTokens.card).withOpacity(0.9),
                borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
                boxShadow: YDesignTokens.shadowMedium,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon,
                        color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
                        size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      message,
                      style: TextStyle(
                        fontFamily: 'PingFang SC',
                        fontSize: 14,
                        color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(overlayEntry);
    Future.delayed(duration, () => overlayEntry.remove());
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, icon: Icons.check_circle_rounded);
  static void error(BuildContext context, String message) =>
      show(context, message: message, icon: Icons.error_rounded);
}

/// Y-Design 加载组件
class YLoading extends StatelessWidget {
  const YLoading({
    super.key,
    this.text,
    this.size = 24.0,
    this.color = YDesignTokens.primary,
  });

  final String? text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        if (text != null) ...[
          const SizedBox(height: 12),
          Text(text!, style: const TextStyle(fontSize: 14, color: YDesignTokens.textSecondary)),
        ],
      ],
    );
  }

  /// 全屏加载单例
  static Future<void> show(BuildContext context, {String text = '加载中...'}) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? YDesignTokens.darkCard
                : Colors.white,
            borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          ),
          child: YLoading(text: text),
        ),
      ),
    );
  }
}
