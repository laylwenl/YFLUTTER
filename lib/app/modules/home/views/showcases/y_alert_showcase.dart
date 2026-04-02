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
          codeSnippet: '''
// 展示不同语义类型的警告提示
YAlert(
  message: '这是一条成功信息',
  type: YAlertType.success, // 绿色风格，用于操作成功
),
YAlert(
  message: '请注意此风险',
  type: YAlertType.warning, // 黄色风格，用于预警提醒
),
YAlert(
  message: '发生了系统错误',
  type: YAlertType.error, // 红色风格，用于错误提示
),
YAlert(
  message: '系统提示信息',
  type: YAlertType.info, // 蓝色风格，常规消息提醒
),
''',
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
          codeSnippet: '''
// 基础警告提示：带有图标的提示横幅
YAlert(
  title: '这是一条成功提示',
  type: YAlertType.success,
),

// 自定义文字和图标
YAlert(
  title: '警告提示标题',
  description: '这里是详细的警告说明文字...',
  type: YAlertType.warning,
),

// 可关闭的警告
YAlert(
  title: '可关闭的提示',
  showClose: true,
  onClose: () => print('Alert closed'),
),
''',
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
