import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 侧边抽屉组件
/// 参考 Ant Design 规范，用于承载复杂的内容或导航
class YDrawer extends StatelessWidget {
  const YDrawer({
    super.key,
    required this.child,
    this.title,
    this.width = 280,
  });

  final Widget child;
  final String? title;
  final double width;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      width: width,
      backgroundColor: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Column(
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: YDesignTokens.spacingM,
                vertical: YDesignTokens.spacingL,
              ),
              child: Row(
                children: [
                  Text(
                    title!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 0.5,
              thickness: 0.5,
              color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
            ),
          ],
          Expanded(child: child),
        ],
      ),
    );
  }
}


