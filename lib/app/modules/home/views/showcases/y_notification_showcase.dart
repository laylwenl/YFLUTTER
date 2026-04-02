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
YNotification.show(
  context,
  message: '标题',
  description: '描述...',
  icon: Icons.notifications,
)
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
