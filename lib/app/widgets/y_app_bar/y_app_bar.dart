import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一导航栏组件
/// 支持沉浸式、大标题与多种动作
class YAppBar extends StatelessWidget implements PreferredSizeWidget {
  const YAppBar({
    super.key,
    required this.title,
    this.showLeading = true,
    this.leading,
    this.actions,
    this.backgroundColor,
    this.centerTitle = true,
    this.bottom,
    this.elevation = 0,
    this.onLeadingPressed,
    this.glassEffect = false,
  });

  final String title;
  final bool showLeading;
  final Widget? leading;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;
  final double elevation;
  final VoidCallback? onLeadingPressed;
  final bool glassEffect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget appBar = AppBar(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
        ),
      ),
      leading: showLeading
          ? (leading ??
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                onPressed: onLeadingPressed ?? () => Navigator.of(context).pop(),
              ))
          : null,
      automaticallyImplyLeading: showLeading,
      actions: actions,
      backgroundColor: backgroundColor ?? (isDark ? YDesignTokens.darkCard : YDesignTokens.card),
      centerTitle: centerTitle,
      elevation: elevation,
      bottom: bottom,
      surfaceTintColor: Colors.transparent,
    );

    if (glassEffect) {
      // 在后续阶段我们将实现真实的毛玻璃滤镜
    }

    return appBar;
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}
