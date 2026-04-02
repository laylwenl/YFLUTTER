import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'shared_showcase.dart';

class YToastShowcase extends StatelessWidget {
  const YToastShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础提示',
          demo: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              YButton(
                text: '默认提示',
                type: YButtonType.outline,
                onPressed: () => YToast.show(context, message: '这是一条提示信息'),
              ),
              YButton(
                text: '成功提示',
                type: YButtonType.outline,
                onPressed: () => YToast.success(context, '操作成功'),
              ),
              YButton(
                text: '错误提示',
                type: YButtonType.outline,
                onPressed: () => YToast.error(context, '操作失败，请重试'),
              ),
            ],
          ),
          codeSnippet: '''
YToast.show(
  context,
  message: '这是一条提示信息',
  icon: Icons.info_outline,
);''',
          params: const {
            'message': 'String — 提示文字（必填）',
            'icon': 'IconData? — 自定义图标',
            'duration': 'Duration — 显示时长，默认 2 秒',
          },
        ),
      ],
    );
  }
}
