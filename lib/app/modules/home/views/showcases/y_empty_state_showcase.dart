import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_alert/y_alert.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_empty_state/y_empty_state.dart';
import 'package:y_flutter/app/widgets/y_result/y_result.dart';

import 'shared_showcase.dart';

class YEmptyStateShowcase extends StatelessWidget {
  const YEmptyStateShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ShowcaseSection(
          title: '基础空状态',
          demo: YEmptyState(
            title: '暂无数据',
          ),
          codeSnippet: '''
YEmptyState(
  title: '暂无数据',
),
''',
          params: {
            'title': 'String - 标题',
            'description': 'String? - 描述文字',
            'image': 'Widget? - 自定义图片',
            'action': 'Widget? - 操作按钮',
          },
        ),
        ShowcaseSection(
          title: '带操作重试的状态',
          demo: YEmptyState(
            title: '加载失败',
            description: '网络连接失败，请重试',
            action: YButton(
              text: '重新加载',
              onPressed: () {},
            ),
          ),
          codeSnippet: '''
// 基础空状态
YEmptyState(
  title: '暂无数据',
  description: '暂无相关订单信息',
),

// 带操作按钮的空状态
YEmptyState(
  title: '网络断开',
  image: YEmptyStateImage.network,
  onAction: () => print('重试'),
  actionText: '重新加载',
),
''',
        ),
        const ShowcaseSection(
          title: '警告提示 (YAlert)',
          demo: Column(
            children: [
              YAlert(message: '普通信息提示'),
              SizedBox(height: 12),
              YAlert(
                message: '成功提示',
                description: '操作已成功处理完毕',
                type: YAlertType.success,
              ),
              SizedBox(height: 12),
              YAlert(
                message: '警告提示',
                type: YAlertType.warning,
              ),
              SizedBox(height: 12),
              YAlert(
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
          params: {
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
