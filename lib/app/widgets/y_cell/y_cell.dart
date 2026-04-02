import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 列表单元格组件
class YCell extends StatelessWidget {
  const YCell({
    super.key,
    required this.title,
    this.note,
    this.description,
    this.leftIcon,
    this.rightIcon,
    this.onTap,
    this.showDivider = true,
    this.padding,
  });

  final String title;
  final String? note;
  final String? description;
  final IconData? leftIcon;
  final Widget? rightIcon;
  final VoidCallback? onTap;
  final bool showDivider;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: padding ??
                const EdgeInsets.symmetric(
                  horizontal: YDesignTokens.spacingM,
                  vertical: YDesignTokens.spacingM,
                ),
            child: Row(
              children: [
                if (leftIcon != null) ...[
                  Icon(
                    leftIcon,
                    size: 20,
                    color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
                        ),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          description!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: YDesignTokens.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    note!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: YDesignTokens.textSecondary,
                    ),
                  ),
                ],
                if (onTap != null || rightIcon != null) ...[
                  const SizedBox(width: 8),
                  rightIcon ??
                      const Icon(
                        Icons.chevron_right_rounded, // Outline (线性)
                        size: 20,
                        color: YDesignTokens.textPlaceholder,
                      ),
                ],
              ],
            ),
          ),
          if (showDivider)
            Padding(
              padding: const EdgeInsets.only(left: YDesignTokens.spacingM),
              child: Container(
                height: 0.5,
                color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
              ),
            ),
        ],
      ),
    );
  }
}

/// Y-Design 单元格组
class YCellGroup extends StatelessWidget {
  const YCellGroup({
    super.key,
    required this.children,
    this.title,
  });

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              YDesignTokens.spacingM,
              YDesignTokens.spacingL,
              YDesignTokens.spacingM,
              YDesignTokens.spacingS,
            ),
            child: Text(
              title!,
              style: const TextStyle(
                fontSize: 14,
                color: YDesignTokens.textSecondary,
              ),
            ),
          ),
        Container(
          color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
          child: Column(children: children),
        ),
      ],
    );
  }
}
