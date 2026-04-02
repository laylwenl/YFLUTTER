import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_select/y_select.dart';
import 'shared_showcase.dart';

class YSelectShowcase extends StatefulWidget {
  const YSelectShowcase({super.key});

  @override
  State<YSelectShowcase> createState() => _YSelectShowcaseState();
}

class _YSelectShowcaseState extends State<YSelectShowcase> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础下拉选择 (YSelect)',
          demo: YSelect(
            options: const ['选项一', '选项二', '选项三', '选项四'],
            value: _selected,
            onChanged: (v) => setState(() => _selected = v),
          ),
          codeSnippet: '''
// 基础单选下拉框
String _selected = '1';
YSelect(
  value: _selected,
  options: const [
    YSelectOption(label: '选项一', value: '1'),
    YSelectOption(label: '选项二', value: '2'),
  ],
  onChanged: (v) => setState(() => _selected = v!),
),
''',
          params: const {
            'options': 'List<String> - 选项列表 (必填)',
            'value': 'String? - 当前选中值',
            'placeholder': 'String - 提示文字',
            'isDisabled': 'bool - 是否禁用',
          },
        ),
      ],
    );
  }
}
