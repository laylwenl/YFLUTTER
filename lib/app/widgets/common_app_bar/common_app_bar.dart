import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';
import 'package:get/get.dart';

/// 公共 AppBar 组件，基于 BrnAppBar 封装
///
/// 使用示例：
/// ```dart
/// CommonAppBar(
///   title: '页面标题',
///   actions: [IconButton(...)],
/// )
/// ```
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// 标题文本
  final String title;

  /// 标题组件（优先级高于 title）
  final Widget? titleWidget;

  /// 左侧返回按钮，默认为 true
  final bool showLeading;

  /// 自定义左侧组件
  final Widget? leading;

  /// 右侧操作按钮列表
  final List<Widget>? actions;

  /// 背景颜色，默认白色
  final Color? backgroundColor;

  /// 前景颜色（文字和图标），默认黑色
  final Color? foregroundColor;

  /// 是否居中标题，默认 true
  final bool centerTitle;

  /// 底部组件（如 TabBar）
  final PreferredSizeWidget? bottom;

  /// 阴影高度，默认 0
  final double elevation;

  /// 自定义返回按钮点击事件
  final VoidCallback? onLeadingPressed;

  const CommonAppBar({
    super.key,
    required this.title,
    this.titleWidget,
    this.showLeading = true,
    this.leading,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.centerTitle = true,
    this.bottom,
    this.elevation = 0,
    this.onLeadingPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        border: Border(
          bottom: bottom == null
              ? const BorderSide(color: Color(0xFFE5E5E5), width: 1)
              : BorderSide.none,
        ),
      ),
      child: BrnAppBar(
        title: titleWidget ?? title,
        leading: _buildLeading(),
        actions: _buildActions(),
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        bottom: bottom != null ? _buildBottomWithDivider(bottom!) : null,
      ),
    );
  }

  PreferredSizeWidget _buildBottomWithDivider(
    PreferredSizeWidget bottomWidget,
  ) {
    return _BottomWithDivider(child: bottomWidget);
  }

  Widget? _buildLeading() {
    // 如果提供了自定义 leading，使用自定义的
    if (leading != null) {
      return leading;
    }

    // 如果不显示 leading，返回 null
    if (!showLeading) {
      return null;
    }

    // 默认返回按钮 - 不添加额外 padding，使用系统默认
    return IconButton(
      icon: Icon(Icons.arrow_back, color: foregroundColor ?? Colors.black),
      onPressed: onLeadingPressed ?? () => Get.back(),
    );
  }

  List<Widget>? _buildActions() {
    if (actions == null || actions!.isEmpty) return null;

    // BrnAppBar 会自动在 actions 最后添加 leftAndRightPadding（默认约 20px）
    // 我们用 Transform 向右移动来减小右边距到 12px
    return [
      Transform.translate(
        offset: const Offset(20, 0), // 向右移动 8px，使右边距从 20 变为 12
        child: Row(mainAxisSize: MainAxisSize.min, children: actions!),
      ),
    ];
  }

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }
}

class _BottomWithDivider extends StatelessWidget
    implements PreferredSizeWidget {
  final PreferredSizeWidget child;

  const _BottomWithDivider({required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 1, color: const Color(0xFFE5E5E5)),
        child,
      ],
    );
  }

  @override
  Size get preferredSize {
    return Size.fromHeight(child.preferredSize.height + 1);
  }
}
