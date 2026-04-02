import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 菜单组件
/// 参考 Ant Design 规范，基于 PopupMenuButton 实现样式统一的下拉菜单。
class YMenu extends StatelessWidget {
  const YMenu({
    super.key,
    required this.items,
    required this.child,
    this.onSelected,
    this.placement = YMenuPlacement.bottomRight,
  });

  /// 菜单项列表
  final List<YMenuItem> items;

  /// 触发菜单的子组件（如按钮、图标）
  final Widget child;

  /// 用户选中菜单项时的回调，返回菜单项的 value
  final ValueChanged<String>? onSelected;

  /// 菜单弹出位置，默认右下方
  final YMenuPlacement placement;

  Offset get _offset {
    switch (placement) {
      case YMenuPlacement.bottomLeft:
        return const Offset(-120, 8);
      case YMenuPlacement.bottomRight:
        return const Offset(0, 8);
      case YMenuPlacement.topRight:
        return const Offset(0, -100);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<String>(
      onSelected: onSelected,
      offset: _offset,
      color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
        side: BorderSide(
          color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
          width: 0.5,
        ),
      ),
      itemBuilder: (context) {
        final List<PopupMenuEntry<String>> entries = [];
        for (final item in items) {
          if (item.isDivider) {
            entries.add(const PopupMenuDivider(height: 1));
            continue;
          }
          entries.add(
            PopupMenuItem<String>(
              value: item.value,
              enabled: !item.isDisabled,
              padding: const EdgeInsets.symmetric(
                horizontal: YDesignTokens.spacingM,
                vertical: YDesignTokens.spacingS,
              ),
              child: Row(
                children: [
                  if (item.icon != null) ...[
                    Icon(
                      item.icon,
                      size: 16,
                      color: item.isDisabled
                          ? YDesignTokens.textDisabled
                          : (item.isDanger
                              ? YDesignTokens.error
                              : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody)),
                    ),
                    const SizedBox(width: YDesignTokens.spacingS),
                  ],
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: YDesignTokens.fontBase,
                      color: item.isDisabled
                          ? YDesignTokens.textDisabled
                          : (item.isDanger
                              ? YDesignTokens.error
                              : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return entries;
      },
      child: child,
    );
  }
}

/// 菜单弹出位置
enum YMenuPlacement { bottomLeft, bottomRight, topRight }

/// 菜单项数据模型
class YMenuItem {
  const YMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.isDisabled = false,
    this.isDanger = false,
    this.isDivider = false,
  });

  /// 唯一标识符（也是 onSelected 的回调值）
  final String value;

  /// 显示文本
  final String label;

  /// 可选图标
  final IconData? icon;

  /// 是否禁用
  final bool isDisabled;

  /// 是否为危险操作（显示红色）
  final bool isDanger;

  /// 是否为分割线（为 true 时其他属性均无效）
  final bool isDivider;
}
