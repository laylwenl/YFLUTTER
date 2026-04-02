import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 通知组件
/// 参考 Ant Design 规范，用于展示较长的全局通知消息
class YNotification {
  YNotification._();

  static void show(
    BuildContext context, {
    required String message,
    String? description,
    IconData? icon,
    Duration duration = const Duration(seconds: 4),
  }) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Positioned(
          top: 60,
          right: 16,
          left: 16,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
                borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
                boxShadow: YDesignTokens.shadowMedium,
                border: Border.all(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider, width: 0.5),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: YDesignTokens.primary, size: 24),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        if (description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            description,
                            style: const TextStyle(fontSize: 14, color: YDesignTokens.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    child: const Icon(Icons.close_rounded, size: 18, color: YDesignTokens.textPlaceholder),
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
}

/// Y-Design 悬浮按钮组件
/// 参考 TDesign 规范
class YFab extends StatelessWidget {
  const YFab({
    super.key,
    required this.onPressed,
    required this.icon,
    this.backgroundColor = YDesignTokens.primary,
    this.foregroundColor = Colors.white,
    this.heroTag,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      heroTag: heroTag,
      child: Icon(icon, size: 24),
    );
  }
}
