import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 底部标签栏组件
/// 参考 TDesign / Bruno 规范，用于应用主导航
class YTabbar extends StatelessWidget {
  const YTabbar({
    super.key,
    required this.currentIndex,
    required this.items,
    this.onTap,
    this.backgroundColor,
  });

  final int currentIndex;
  final List<YTabbarItem> items;
  final ValueChanged<int>? onTap;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? (isDark ? YDesignTokens.darkCard : YDesignTokens.card),
        border: Border(
          top: BorderSide(
            color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
            width: 0.5,
          ),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: YDesignTokens.primary,
        unselectedItemColor: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: items.map((item) => BottomNavigationBarItem(
          icon: Icon(item.icon, size: 24),
          activeIcon: item.activeIcon != null ? Icon(item.activeIcon, size: 24) : null,
          label: item.label,
        )).toList(),
      ),
    );
  }
}

class YTabbarItem {
  const YTabbarItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
}

/// Y-Design 标签页组件
/// 参考 Ant Design 规范，支持平滑切换与多种样式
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
              unselectedLabelColor: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary,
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
