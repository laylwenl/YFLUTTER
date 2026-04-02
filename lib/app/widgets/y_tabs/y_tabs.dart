import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 标签页组件
/// 支持平滑切换与多种样式
class YTabs extends StatelessWidget {
  const YTabs({
    super.key,
    required this.tabs,
    required this.children,
    this.currentIndex = 0,
    this.onTap,
    this.isScrollable = false,
  });

  final List<String> tabs;
  final List<Widget> children;
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTabController(
      length: tabs.length,
      initialIndex: currentIndex,
      child: Column(
        children: [
          Container(
            color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
            child: TabBar(
              onTap: onTap,
              isScrollable: isScrollable,
              labelColor: YDesignTokens.primary,
              unselectedLabelColor:
                  isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary,
              indicatorColor: YDesignTokens.primary,
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: Colors.transparent,
              tabs: tabs.map((tab) => Tab(text: tab)).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}
