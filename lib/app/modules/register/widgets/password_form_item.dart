import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';

/// 密码输入表单项
/// 完全模仿 BrnTextInputFormItem 的布局，但支持多个后缀图标
class PasswordFormItem extends StatelessWidget {

  const PasswordFormItem({
    required this.title, required this.hint, required this.controller, required this.suffixIcons, super.key,
    this.isRequire = false,
    this.onChanged,
  });
  final String title;
  final String hint;
  final bool isRequire;
  final TextEditingController controller;
  final List<Widget> suffixIcons;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return BrnTextInputFormItem(
      title: title,
      hint: hint,
      isRequire: isRequire,
      controller: controller,
      backgroundColor: Colors.transparent,
      onChanged: onChanged,
    );
  }
}
