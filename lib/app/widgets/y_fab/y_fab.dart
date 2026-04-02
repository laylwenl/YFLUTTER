import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 悬浮按钮组件
class YFab extends StatelessWidget {
  const YFab({
    required this.onPressed,
    required this.icon,
    super.key,
    this.backgroundColor = YDesignTokens.primary,
    this.foregroundColor = Colors.white,
    this.heroTag,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      heroTag: heroTag,
      child: Icon(icon, size: 24),
    );
  }
}
