import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_alert/y_alert.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'shared_showcase.dart';

class YAlertShowcase extends StatelessWidget {
  const YAlertShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '四种状态',
          demo: Column(
            children: [
              YAlert(message: '这是一条信息提示', type: YAlertType.info),
              const SizedBox(height: 12),
              YAlert(message: '操作成功！', type: YAlertType.success),
              const SizedBox(height: 12),
              YAlert(message: '请注意此操作的风险', type: YAlertType.warning),
              const SizedBox(height: 12),
              YAlert(message: '发生了一个错误', type: YAlertType.error),
            ],
          ),
          codeSnippet: '''YAlert(message: '信息', type: YAlertType.info)
YAlert(message: '成功', type: YAlertType.success)
YAlert(message: '警告', type: YAlertType.warning)
YAlert(message: '错误', type: YAlertType.error)''',
          params: const {
            'message': 'String — 主要提示文字（必填）',
            'description': 'String? — 补充说明文字',
            'type': 'YAlertType — info/success/warning/error，默认 info',
            'showIcon': 'bool — 是否显示图标，默认 true',
          },
        ),
        ShowcaseSection(
          title: '带描述的提示',
          demo: Column(
            children: [
              YAlert(
                message: '账户安全提醒',
                description: '检测到您的账号在新设备登录，如非本人操作请立即修改密码。',
                type: YAlertType.warning,
              ),
              const SizedBox(height: 12),
              YAlert(
                message: '提交成功',
                description: '您的申请已提交，预计 1-3 个工作日内审核完成。',
                type: YAlertType.success,
              ),
            ],
          ),
          codeSnippet: '''YAlert(
  message: '账户安全提醒',
  description: '补充说明文字...',
  type: YAlertType.warning,
)''',
        ),
        ShowcaseSection(
          title: '不显示图标',
          demo: YAlert(
            message: '这是一条无图标的信息横幅',
            showIcon: false,
            type: YAlertType.info,
          ),
          codeSnippet: '''YAlert(
  message: '无图标提示',
  showIcon: false,
)''',
        ),
      ],
    );
  }
}
