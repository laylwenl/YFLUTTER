import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_input/y_input.dart';
import 'package:y_flutter/app/widgets/y_input_number/y_input_number.dart';
import 'package:y_flutter/app/widgets/y_stepper/y_stepper.dart';
import 'package:y_flutter/app/widgets/y_select/y_select.dart'; // YForm is here
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YInputShowcase extends StatefulWidget {
  const YInputShowcase({super.key});

  @override
  State<YInputShowcase> createState() => _YInputShowcaseState();
}

class _YInputShowcaseState extends State<YInputShowcase> {
  final TextEditingController _inputController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础输入框 (YInput)',
          demo: Column(
            children: [
              YInput(
                controller: _inputController,
                label: '账户名',
                placeholder: '请输入用户名',
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
              ),
              const SizedBox(height: 16),
              const YInput(
                label: '密码模式',
                placeholder: '请输入登录密码',
                obscureText: true,
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
              ),
              const SizedBox(height: 16),
              const YInput(
                label: '禁用状态 (只读模式)',
                placeholder: '该输入框目前只读',
                readOnly: true,
                prefixIcon: Icon(Icons.block_rounded, size: 20),
              ),
            ],
          ),
          codeSnippet: '''
  label: '密码模式',
  placeholder: '请输入登录密码',
  obscureText: true, // 开启内容隐藏
  prefixIcon: Icon(Icons.lock_outline),
)

// 禁用/只读输入框
YInput(
  label: '禁用状态',
  placeholder: '该输入框目前只读',
  readOnly: true, // 设置为只读模式
  prefixIcon: Icon(Icons.block),
)''',
          params: const {
            'label': 'String? - 标签文字',
            'placeholder': 'String? - 提示文字',
            'prefixIcon': 'Widget? - 前缀图标',
            'suffixIcon': 'Widget? - 后缀图标',
            'obscureText': 'bool - 是否隐藏内容 (密码模式)',
            'maxLength': 'int? - 最大字符长度',
            'showClear': 'bool - 是否显示清除按钮 (默认 true)',
            'isDisabled': 'bool - 是否禁用状态',
          },
        ),
      ],
    );
  }
}
