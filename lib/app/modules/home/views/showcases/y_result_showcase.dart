import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_alert/y_alert.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YResultShowcase extends StatelessWidget {
  const YResultShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基本用法',
          demo: Column(
            children: [
              YResult(
                title: '提交成功',
                subTitle: '您的订单已提交成功，请耐心等待配送。',
                status: YAlertType.success,
              ),
              const Divider(),
              YResult(
                title: '账户异常',
                subTitle: '您在另一台设备登录，请重新验证。',
                status: YAlertType.warning,
              ),
            ],
          ),
          codeSnippet: '''
YResult(
  title: '提交成功',
  subTitle: '说明文字...',
  status: YAlertType.success,
)
''',
          params: const {
            'title': 'String — 标题 (必填)',
            'subTitle': 'String? — 副标题/说明文字',
            'status': 'YAlertType — 状态枚举 (success/error/warning/info)',
            'icon': 'Widget? — 自定义图标',
            'extra': 'Widget? — 底部额外操作区',
          },
        ),
      ],
    );
  }
}
