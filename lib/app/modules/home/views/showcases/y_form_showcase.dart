import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_form/y_form.dart';
import 'package:y_flutter/app/widgets/y_input/y_input.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';

import 'shared_showcase.dart';

class YFormShowcase extends StatefulWidget {
  const YFormShowcase({super.key});

  @override
  State<YFormShowcase> createState() => _YFormShowcaseState();
}

class _YFormShowcaseState extends State<YFormShowcase> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础表单布局 (YForm)',
          demo: YForm(
            formKey: _formKey,
            spacing: 12,
            children: [
              const YInput(
                label: '账户名',
                placeholder: '请输入手机号或邮箱',
                isRequired: true,
                prefixIcon: Icon(Icons.account_circle_outlined, size: 20),
              ),
              const YInput(
                label: '密码',
                placeholder: '请输入登录密码',
                obscureText: true,
                isRequired: true,
                prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
              ),
              const SizedBox(height: 12),
              YButton(
                text: '登录',
                type: YButtonType.primary,
                isBlock: true,
                onPressed: () {
                  if (_formKey.currentState?.validate() ?? false) {
                    YToast.success(context, '准备提交数据');
                  }
                },
              ),
            ],
          ),
          codeSnippet: '''
// 基础表单：使用 GlobalKey 进行整体验证
final _formKey = GlobalKey<FormState>();

  ],
)''',
          params: const {
            'formKey': 'GlobalKey<FormState>? — 用于管理表单状态及触发表单验证',
            'spacing': 'double — 表单子项之间的垂直间距，默认 12.0',
            'children': 'List<Widget> — 表单子元素列表',
          },
        ),
      ],
    );
  }
}
