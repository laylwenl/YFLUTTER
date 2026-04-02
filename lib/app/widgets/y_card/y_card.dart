import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一卡片组件
/// 参考 Ant Design 规范，强调极简、通透
class YCard extends StatelessWidget {
  const YCard({
    super.key,
    required this.child,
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
          border: showBorder ? Border.all(
            color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
            width: 0.5,
          ) : null,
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

/// Y-Design 区块标题组件
/// 参考 Bruno 规范
class YSectionTitle extends StatelessWidget {
  const YSectionTitle({
    super.key,
    required this.title,
    this.subTitle,
    this.extra,
    this.showMarker = true,
  });

  final String title;
  final String? subTitle;
  final Widget? extra;
  final bool showMarker;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: YDesignTokens.spacingM,
        vertical: YDesignTokens.spacingM,
      ),
      child: Row(
        children: [
          if (showMarker) ...[
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: YDesignTokens.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subTitle != null) ...[
            const SizedBox(width: 8),
            Text(
              subTitle!,
              style: const TextStyle(
                fontSize: 12,
                color: YDesignTokens.textSecondary,
              ),
            ),
          ],
          const Spacer(),
          if (extra != null) extra!,
        ],
      ),
    );
  }
}
