import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一图标展示组件
/// 支持线性 (Outline) 风格，基于常用的图标库进行封装
class YIcon extends StatelessWidget {
  const YIcon(
    this.icon, {
    super.key,
    this.size = 20.0,
    this.color,
  });

  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = color ?? theme.iconTheme.color;

    return Icon(
      icon,
      size: size,
      color: iconColor,
    );
  }
}
