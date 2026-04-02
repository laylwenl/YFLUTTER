import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_empty_state/y_empty_state.dart';
import 'package:y_flutter/app/widgets/y_alert/y_alert.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YEmptyStateShowcase extends StatelessWidget {
  const YEmptyStateShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础空状态',
          demo: YEmptyState.noData(),
          codeSnippet: '''
YEmptyState.noData(),
''',
          params: const {
            'title': 'String? - 标题',
            'buttonText': 'String? - 按钮文字',
            'onRetry': 'VoidCallback? - 重试回调',
            'icon': 'IconData? - 自定义图标',
          },
        ),
        ShowcaseSection(
          title: '带操作重试的状态',
          demo: YEmptyState.error(
            onRetry: () {},
          ),
          codeSnippet: '''
YEmptyState.error(
  onRetry: () { ... },
),
''',
        ),
        ShowcaseSection(
          title: '警告提示 (YAlert)',
          demo: Column(
            children: [
              const YAlert(message: '普通信息提示'),
              const SizedBox(height: 12),
              const YAlert(
                message: '成功提示',
                description: '操作已成功处理完毕',
                type: YAlertType.success,
              ),
              const SizedBox(height: 12),
              const YAlert(
                message: '警告提示',
                type: YAlertType.warning,
              ),
              const SizedBox(height: 12),
              const YAlert(
                message: '致命错误发生',
                type: YAlertType.error,
              ),
            ],
          ),
          codeSnippet: '''
YAlert(message: '普通信息'),
YAlert(
  message: '成功',
  description: '具体说明',
  type: YAlertType.success,
),
''',
          params: const {
            'message': 'String - 主要信息 (必填)',
            'description': 'String? - 详细描述',
            'type': 'YAlertType - info, success, warning, error',
            'showIcon': 'bool - 是否显示图标',
          },
        ),
        ShowcaseSection(
          title: '结果页 (YResult)',
          demo: YResult(
            title: '支付完成',
            subTitle: '您的订单已支付成功，商家正在处理',
            extra: YButton(text: '查看详情', onPressed: () {}),
            status: YAlertType.success,
          ),
          codeSnippet: '''
YResult(
  title: '支付完成',
  status: YAlertType.success,
  extra: YButton(text: '查看详情', onPressed: () {}),
)
''',
          params: const {
            'title': 'String - 结果标题',
            'subTitle': 'String? - 细说明内容',
            'status': 'YAlertType - 状态类型',
            'extra': 'Widget? - 额外操作区域',
          },
        ),
      ],
    );
  }
}
