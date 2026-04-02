import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_radio/y_radio.dart';

import 'shared_showcase.dart';

class YRadioShowcase extends StatefulWidget {
  const YRadioShowcase({super.key});

  @override
  State<YRadioShowcase> createState() => _YRadioShowcaseState();
}

class _YRadioShowcaseState extends State<YRadioShowcase> {
  String _selectedValue = '1';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础单选框 (YRadio)',
          demo: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YRadio(
                value: '1',
                groupValue: _selectedValue,
                label: '选项一：标准配送',
                onChanged: (v) => setState(() => _selectedValue = v),
              ),
              const SizedBox(height: 12),
              YRadio(
                value: '2',
                groupValue: _selectedValue,
                label: '选项二：极速达 (+¥12)',
                onChanged: (v) => setState(() => _selectedValue = v),
              ),
              const SizedBox(height: 12),
              const YRadio(
                value: '3',
                groupValue: '1',
                label: '选项三：已禁用项',
                isDisabled: true,
              ),
            ],
          ),
          codeSnippet: '''
// 基础单选框
String _val = 'A';
YRadio<String>(
  value: 'A',
  groupValue: _val,
  label: '选项 A',
  onChanged: (v) => setState(() => _val = v!),
),

// 禁用单选
YRadio(
  value: 'B',
  groupValue: 'A',
  label: '禁用项',
  isDisabled: true,
  onChanged: (_) {},
),
''',
          params: const {
            'value': 'dynamic — 本选项的值（必填）',
            'groupValue': 'dynamic — 当前选中值（必填）',
            'label': 'String? — 标签文字',
            'isDisabled': 'bool — 是否禁用',
            'onChanged': 'ValueChanged? — 状态改变回调',
          },
        ),
      ],
    );
  }
}
