import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_checkbox/y_checkbox.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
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
          codeSnippet: '''// YRadio 通过 value 和 groupValue 判断是否选中
String _selectedValue = '1';

YRadio(
  value: '1',
  groupValue: _selectedValue,
  label: '选项文字',
  onChanged: (v) => setState(() => _selectedValue = v),
)''',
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
