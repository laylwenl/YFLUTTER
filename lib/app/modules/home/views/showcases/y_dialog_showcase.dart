import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_dialog/y_dialog.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YDialogShowcase extends StatelessWidget {
  const YDialogShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '确认对话框 (YDialog)',
          demo: YSpace(
            wrap: true,
            children: [
              YButton(
                text: '标准对话框',
                onPressed: () => YDialog.show(
                  context,
                  title: '操作确认',
                  content: '您确定要退出当前账号吗？',
                  onConfirm: () {
                    YToast.show(context, message: '已退出');
                    Navigator.pop(context);
                  },
                ),
              ),
              YButton(
                text: '无取消按钮',
                type: YButtonType.outline,
                onPressed: () => YDialog.show(
                  context,
                  title: '系统通知',
                  content: '您的会员已到期，请及时续费',
                  showCancel: false,
                  confirmText: '去续费',
                ),
              ),
            ],
          ),
          codeSnippet: '''
    // 处理取消逻辑 (可选)
    Navigator.pop(context);
  },
)

// 通知类对话框，隐藏取消按钮
YDialog.show(
  context,
  title: '系统通知',
  content: '您的会员已到期，请及时续费',
  showCancel: false, // 隐藏取消按钮，用于强制告知场景
  confirmText: '去续费', // 自定义按钮文字
)
''',
          params: const {
            'title': 'String - 对话框标题',
            'content': 'String? - 具体说明内容',
            'confirmText': 'String - 确认按钮文字',
            'cancelText': 'String - 取消按钮文字',
            'showCancel': 'bool - 是否显示取消按钮',
            'onConfirm': 'VoidCallback? - 确认回调',
            'onCancel': 'VoidCallback? - 取消回调',
          },
        ),
      ],
    );
  }
}
