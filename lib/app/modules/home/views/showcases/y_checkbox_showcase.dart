import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_checkbox/y_checkbox.dart';
import 'shared_showcase.dart';

class YCheckboxShowcase extends StatefulWidget {
  const YCheckboxShowcase({super.key});

  @override
  State<YCheckboxShowcase> createState() => _YCheckboxShowcaseState();
}

class _YCheckboxShowcaseState extends State<YCheckboxShowcase> {
  bool _check1 = false;
  bool _check2 = true;
  bool _check3 = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '复选框 (YCheckbox)',
          demo: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YCheckbox(
                value: _check1,
                label: '未选中状态',
                onChanged: (v) => setState(() => _check1 = v),
              ),
              const SizedBox(height: 12),
              YCheckbox(
                value: _check2,
                label: '已选中状态',
                onChanged: (v) => setState(() => _check2 = v),
              ),
              const SizedBox(height: 12),
              const YCheckbox(value: false, label: '禁用未选中', isDisabled: true),
              const SizedBox(height: 12),
              const YCheckbox(value: true, label: '禁用已选中', isDisabled: true),
            ],
          ),
          codeSnippet: '''
// 基础复选框
bool _checked = false;
YCheckbox(
  label: '同意用户协议',
  value: _checked,
  onChanged: (val) => setState(() => _checked = val),
),

// 禁用状态
YCheckbox(
  label: '不可选选项',
  value: true,
  disabled: true,
  onChanged: (_) {},
),
''',
          params: const {
            'value': 'bool — 是否选中（必填）',
            'onChanged': 'ValueChanged<bool>? — 状态改变回调',
            'label': 'String? — 右侧标签文字',
            'isDisabled': 'bool — 是否禁用，默认 false',
          },
        ),
        ShowcaseSection(
          title: '多选组示例',
          demo: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('请选择喜欢的水果：', style: TextStyle(fontSize: 14)),
              const SizedBox(height: 12),
              YCheckbox(
                value: _check1,
                label: '🍎 苹果',
                onChanged: (v) => setState(() => _check1 = v),
              ),
              const SizedBox(height: 8),
              YCheckbox(
                value: _check2,
                label: '🍊 橙子',
                onChanged: (v) => setState(() => _check2 = v),
              ),
              const SizedBox(height: 8),
              YCheckbox(
                value: _check3,
                label: '🍇 葡萄',
                onChanged: (v) => setState(() => _check3 = v),
              ),
            ],
          ),
          codeSnippet: '''// 多个 YCheckbox 独立管理状态
Column(
  children: [
    YCheckbox(value: _check1, label: '苹果', onChanged: ...),
    YCheckbox(value: _check2, label: '橙子', onChanged: ...),
  ],
)''',
        ),
      ],
    );
  }
}
