import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_picker/y_single_picker.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YPickerShowcase extends StatefulWidget {
  const YPickerShowcase({super.key});

  @override
  State<YPickerShowcase> createState() => _YPickerShowcaseState();
}

class _YPickerShowcaseState extends State<YPickerShowcase> {
  final List<String> _options = ['选项一', '选项二', '选项三', '选项四', '选项五'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '滚动选择器 (YPicker)',
          demo: Center(
            child: ElevatedButton(
              onPressed: () => YPicker.show(
                context,
                title: '选择分类',
                options: _options,
                onConfirm: (index) {
                  YToast.show(context, message: '选中了: ${_options[index]}');
                },
              ),
              child: const Text('显示单列选择器'),
            ),
          ),
          codeSnippet: '''
// 基础选择器：底部弹出的单列选择
YPicker.show(
  context,
  title: '请选择性别',
  options: ['男', '女', '保密'],
  onConfirm: (val) => print('选择了: \$val'),
);

// 多列选择器
YPicker.show(
  context,
  title: '身高体重',
  options: [
    ['160cm', '170cm', '180cm'],
    ['60kg', '70kg', '80kg'],
  ],
  onConfirm: (vals) => print('选择了: \$vals'),
);
''',
          params: const {
            'context': 'BuildContext - 上下文 (必填)',
            'title': 'String - 选择器标题',
            'options': 'List<String> - 选项列表 (必填)',
            'onConfirm': 'Function(int) - 选中后的索引回调',
          },
        ),
      ],
    );
  }
}
