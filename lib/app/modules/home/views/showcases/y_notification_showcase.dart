import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_notification/y_notification.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'shared_showcase.dart';

class YNotificationShowcase extends StatelessWidget {
  const YNotificationShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '全局通知 (YNotification)',
          demo: YButton(
            text: '发送通知',
            onPressed: () => YNotification.show(
              context,
              message: '新消息提醒',
              description: '您有新的系统消息，请及时查看。这是展示较长内容的通知栏示例。',
              icon: Icons.notifications_active_rounded,
            ),
          ),
          codeSnippet: '''
// 基础通知：在屏幕顶部淡入淡出显示
YNotification.show(
  context,
  title: '支付成功',
  message: '您的订单已成功完成支付，金额 ¥99.00',
  type: YAlertType.success,
  duration: const Duration(seconds: 3),
);

// 警告通知
YNotification.show(
  context,
  title: '网络延迟',
  message: '当前网络状态不稳定，请检查连接',
  type: YAlertType.warning,
);
''',
          params: const {
            'message': 'String - 通知主要标题',
            'description': 'String? - 通知详细内容',
            'icon': 'IconData? - 左侧显示图标',
            'duration': 'Duration - 持续时间 (默认 4s)',
          },
        ),
      ],
    );
  }
}
