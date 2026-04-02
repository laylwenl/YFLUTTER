import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 底部标签栏组件
/// 用于应用主导航
class YTabbar extends StatelessWidget {
  const YTabbar({
    required this.currentIndex,
    required this.items,
    super.key,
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
        items: items
            .map((item) => BottomNavigationBarItem(
                  icon: Icon(item.icon, size: 24),
                  activeIcon: item.activeIcon != null ? Icon(item.activeIcon, size: 24) : null,
                  label: item.label,
                ))
            .toList(),
      ),
    );
  }
}

class YTabbarItem {
  const YTabbarItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
}
