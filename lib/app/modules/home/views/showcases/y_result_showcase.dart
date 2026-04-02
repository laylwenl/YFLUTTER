import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_result/y_result.dart';

import 'shared_showcase.dart';

class YResultShowcase extends StatelessWidget {
  const YResultShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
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
              Divider(),
              YResult(
                title: '账户异常',
                subTitle: '您在另一台设备登录，请重新验证。',
                status: YAlertType.warning,
              ),
            ],
          ),
          codeSnippet: '''
// 成功结果页
YResult(
  status: YResultStatus.success,
  title: '提交成功',
  subTitle: '请等待后台审核，审核通过后将以短信形式通知。',
  actions: [
    YButton(text: '返回列表', type: YButtonType.primary, onPressed: () {}),
    YButton(text: '查看详情', onPressed: () {}),
  ],
),

// 错误结果页
YResult(
  status: YResultStatus.error,
  title: '支付失败',
  subTitle: '银行卡余额不足，请检查后重试。',
),
''',
          params: {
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
