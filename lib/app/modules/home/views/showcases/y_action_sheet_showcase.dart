import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_dialog/y_dialog.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YActionSheetShowcase extends StatelessWidget {
  const YActionSheetShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础动作面板 (YActionSheet)',
          demo: Center(
            child: OutlinedButton(
              onPressed: () => YActionSheet.show(
                context,
                title: '请选择您的操作',
                actions: [
                  YActionItem(
                    label: '选项一', 
                    onTap: () => YToast.show(context, message: '点击了选项一')
                  ),
                  YActionItem(
                    label: '选项二', 
                    onTap: () => YToast.show(context, message: '点击了选项二')
                  ),
                  YActionItem(
                    label: '危险选项', 
                    isDanger: true, 
                    onTap: () => YToast.show(context, message: '点击了危险选项')
                  ),
                ],
              ),
              child: const Text('唤起动作面板'),
            ),
          ),
          codeSnippet: '''
// 基础用法：底部滑出的动作菜单
YActionSheet.show(
  context,
  title: '确认进行此操作吗',
  actions: [
    YActionItem(label: '选项一', onClick: () {}),
    YActionItem(label: '选项二', onClick: () {}),
    YActionItem(
      label: '危险操作',
      isDanger: true,
      onClick: () {},
    ),
  ],
);
''',
          params: const {
            'actions': 'List<YActionItem> — 选项列表 (必填)',
            'title': 'String? — 面板顶部标题',
            'cancelText': 'String — 取消按钮文字，默认 "取消"',
          },
        ),
      ],
    );
  }
}
