import 'package:flutter/material.dart';

/// Y-Design 表单组件
/// 用于组织和管理数据输入组件，内置标准 Flutter Form 功能
class YForm extends StatelessWidget {
  const YForm({
    required this.children,
    super.key,
    this.formKey,
    this.spacing = 12.0,
    this.onChanged,
  });

  /// 表单子项
  final List<Widget> children;

  /// 表单状态 Key，用于触发验证和重置
  final GlobalKey<FormState>? formKey;

  /// 子项之间的垂直间距
  final double spacing;

  /// 表单数据变更回调
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      onChanged: onChanged,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children.map((child) {
          final isLast = children.last == child;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : spacing),
            child: child,
          );
        }).toList(),
      ),
    );
  }
}
