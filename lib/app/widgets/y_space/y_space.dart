import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 布局间距组件
/// 参考 Ant Design 规范
class YSpace extends StatelessWidget {
  const YSpace({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
    this.size = YDesignTokens.spacingS,
    this.alignment,
    this.wrap = false,
  });

  /// 间距内的组件列表
  final List<Widget> children;

  /// 排列方向
  final Axis direction;

  /// 间距大小
  final double size;

  /// 对齐方式
  final MainAxisAlignment? alignment;

  /// 是否换行 (仅对水平方向有效)
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    final List<Widget> spacedChildren = [];
    for (var i = 0; i < children.length; i++) {
      spacedChildren.add(children[i]);
      if (i < children.length - 1) {
        spacedChildren.add(
          direction == Axis.horizontal
              ? SizedBox(width: size)
              : SizedBox(height: size),
        );
      }
    }

    if (direction == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: alignment ?? MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: spacedChildren,
      );
    }

    if (wrap) {
      return Wrap(
        direction: Axis.horizontal,
        spacing: size,
        runSpacing: size,
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: alignment ?? MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: spacedChildren,
    );
  }
}
