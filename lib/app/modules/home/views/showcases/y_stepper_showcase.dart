import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_stepper/y_stepper.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YStepperShowcase extends StatefulWidget {
  const YStepperShowcase({super.key});

  @override
  State<YStepperShowcase> createState() => _YStepperShowcaseState();
}

class _YStepperShowcaseState extends State<YStepperShowcase> {
  int _count = 1;
  int _count2 = 3;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '数量步进器 (YStepper)',
          demo: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('购买数量：'),
                  const SizedBox(width: 12),
                  YStepper(
                    value: _count,
                    min: 1,
                    max: 99,
                    onChanged: (v) => setState(() => _count = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('步长为 5：'),
                  const SizedBox(width: 12),
                  YStepper(
                    value: _count2,
                    step: 5,
                    min: 0,
                    max: 100,
                    onChanged: (v) => setState(() => _count2 = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('已禁用：'),
                  const SizedBox(width: 12),
                  const YStepper(value: 5, isDisabled: true),
                ],
              ),
            ],
          ),
          codeSnippet: '''
// 基础步进器：用于数量加减
int _count = 1;
YStepper(
  value: _count,
  min: 1,
  max: 10,
  onChanged: (val) => setState(() => _count = val),
),

// 禁用状态
YStepper(
  value: 5,
  disabled: true,
  onChanged: (_) {},
),
''',
          params: const {
            'value': 'int — 当前值（必填）',
            'onChanged': 'ValueChanged<int>? — 值改变回调',
            'min': 'int? — 最小值限制',
            'max': 'int? — 最大值限制',
            'step': 'int — 步长，默认 1',
            'isDisabled': 'bool — 是否禁用，默认 false',
          },
        ),
      ],
    );
  }
}
