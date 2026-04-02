import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 面包屑组件
class YBreadcrumb extends StatelessWidget {
  const YBreadcrumb({
    required this.items,
    super.key,
    this.separator = '/',
  });

  final List<YBreadcrumbItem> items;
  final String separator;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: List.generate(
        items.length * 2 - 1,
        (index) {
          if (index.isOdd) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                separator,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary,
                ),
              ),
            );
          }

          final itemIndex = index ~/ 2;
          final item = items[itemIndex];
          final isLast = itemIndex == items.length - 1;

          return GestureDetector(
            onTap: isLast ? null : item.onTap,
            child: Text(
              item.label,
              style: TextStyle(
                fontSize: 14,
                color: isLast
                    ? (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody)
                    : YDesignTokens.primary,
                fontWeight: isLast ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }
}

class YBreadcrumbItem {
  const YBreadcrumbItem({
    required this.label,
    this.onTap,
  });

  final String label;
  final VoidCallback? onTap;
}
