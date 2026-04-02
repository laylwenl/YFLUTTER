import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_input_number/y_input_number.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YInputNumberShowcase extends StatefulWidget {
  const YInputNumberShowcase({super.key});

  @override
  State<YInputNumberShowcase> createState() => _YInputNumberShowcaseState();
}

class _YInputNumberShowcaseState extends State<YInputNumberShowcase> {
  double _val = 10.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '数字输入框 (YInputNumber)',
          demo: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('当前数值:'),
              YInputNumber(
                value: _val,
                onChanged: (v) => setState(() => _val = v),
                min: 0,
                max: 100,
                step: 0.5,
                precision: 1,
              ),
            ],
          ),
          codeSnippet: '''YInputNumber(
  value: _val,
  onChanged: (v) => setState(() => _val = v),
  min: 0,
  max: 100,
  step: 0.5,     // 步长
  precision: 1,  // 小数保留位数
)''',
          params: const {
            'value': 'double — 当前数值（必填）',
            'onChanged': 'ValueChanged<double>? — 改变回调',
            'min': 'double? — 最小值',
            'max': 'double? — 最大值',
            'step': 'double — 步长，默认 1.0',
            'precision': 'int — 小数位数精度',
            'isDisabled': 'bool — 是否禁用',
          },
        ),
      ],
    );
  }
}
