import 'package:flutter/material.dart';

/// Y-Design 24-列栅格系统 - 行
/// 参考 Ant Design 规范
class YRow extends StatelessWidget {
  const YRow({
    super.key,
    required this.children,
    this.gutter = 0,
    this.justify = MainAxisAlignment.start,
    this.align = CrossAxisAlignment.start,
  });

  final List<YCol> children;
  final double gutter;
  final MainAxisAlignment justify;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter / 2),
      child: Row(
        mainAxisAlignment: justify,
        crossAxisAlignment: align,
        children: children.map((col) {
          return col._withGutter(gutter);
        }).toList(),
      ),
    );
  }
}

/// Y-Design 24-列栅格系统 - 列
class YCol extends StatelessWidget {
  const YCol({
    super.key,
    required this.child,
    this.span = 24,
    this.offset = 0,
  });

  final Widget child;

  /// 栅格占位格数 (1-24)
  final int span;

  /// 栅格左侧的间隔格数
  final int offset;

  Widget _withGutter(double gutter) {
    return Expanded(
      flex: span,
      child: Padding(
        padding: EdgeInsets.only(
          left: (gutter / 2) + (offset > 0 ? (offset / 24.0) : 0),
          right: gutter / 2,
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
