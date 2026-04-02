import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_select/y_select.dart'; // YForm is here
import 'package:y_flutter/app/widgets/y_input/y_input.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YFormShowcase extends StatelessWidget {
  const YFormShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础表单布局 (YForm)',
          demo: YForm(
            children: [
              const YInput(
                label: '账户名',
                placeholder: '请输入手机号或邮箱',
                prefixIcon: Icon(Icons.account_circle_outlined, size: 20),
              ),
              const YInput(
                label: '密码',
                placeholder: '请输入登录密码',
                obscureText: true,
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
              ),
              const SizedBox(height: 12),
              YButton(
                text: '登录',
                type: YButtonType.primary,
                isBlock: true,
                onPressed: () => YToast.success(context, '模拟登录请求...'),
              ),
            ],
          ),
          codeSnippet: '''YForm(
  children: [
    YInput(label: '用户名', ...),
    YInput(label: '密码', obscureText: true, ...),
    YButton(text: '登录', onPressed: ...),
  ],
)''',
          params: const {
            'children': 'List<Widget> — 表单子元素，内部支持垂直布局',
            'padding': 'EdgeInsets? — 内边距',
          },
        ),
      ],
    );
  }
}
