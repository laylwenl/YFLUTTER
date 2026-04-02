import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一卡片组件
/// 强调极简、通透的设计风格
class YCard extends StatelessWidget {
  const YCard({
    required this.child,
    super.key,
    this.title,
    this.extra,
    this.padding,
    this.margin,
    this.radius,
    this.showBorder = true,
    this.shadow = false,
    this.onTap,
    this.footer,
  });

  final Widget child;
  final String? title;
  final Widget? extra;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final bool showBorder;
  final bool shadow;
  final VoidCallback? onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        decoration: BoxDecoration(
          color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
          borderRadius: BorderRadius.circular(radius ?? YDesignTokens.radiusM),
          border: showBorder
              ? Border.all(
                  color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
                  width: 0.5,
                )
              : null,
          boxShadow: shadow ? YDesignTokens.shadowLow : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null || extra != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: YDesignTokens.spacingM,
                  vertical: YDesignTokens.spacingM,
                ),
                child: Row(
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const Spacer(),
                    if (extra != null) extra!,
                  ],
                ),
              ),
              Divider(
                height: 0.5,
                thickness: 0.5,
                color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
              ),
            ],
            Padding(
              padding: padding ?? const EdgeInsets.all(YDesignTokens.spacingM),
              child: child,
            ),
            if (footer != null) ...[
              Divider(
                height: 0.5,
                thickness: 0.5,
                color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
              ),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
