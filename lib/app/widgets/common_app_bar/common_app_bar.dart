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
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E5E5), width: 1)),
      ),
      child: BrnAppBar(
        title: title,
        leading: _buildLeading(),
        actions: actions,
        backgroundColor: backgroundColor ?? Colors.white,
        automaticallyImplyLeading: false,
        bottom: bottom,
      ),
    );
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

    // 默认返回按钮
    return IconButton(
      icon: Icon(Icons.arrow_back, color: foregroundColor ?? Colors.black),
      onPressed: onLeadingPressed ?? () => Get.back(),
    );
  }

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }
}
