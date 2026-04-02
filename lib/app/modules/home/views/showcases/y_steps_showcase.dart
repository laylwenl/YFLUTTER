import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_steps/y_steps.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YStepsShowcase extends StatefulWidget {
  const YStepsShowcase({super.key});

  @override
  State<YStepsShowcase> createState() => _YStepsShowcaseState();
}

class _YStepsShowcaseState extends State<YStepsShowcase> {
  int _currentStep = 1;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '横向步骤条',
          demo: Column(
            children: [
              YSteps(
                current: _currentStep,
                steps: const [
                  YStepItem(title: '步骤一', description: '已完成'),
                  YStepItem(title: '步骤二', description: '进行中'),
                  YStepItem(title: '步骤三', description: '待处理'),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  YButton(
                    text: '上一步',
                    type: YButtonType.outline,
                    size: YButtonSize.small,
                    onPressed: _currentStep > 0
                        ? () => setState(() => _currentStep--)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  YButton(
                    text: '下一步',
                    size: YButtonSize.small,
                    onPressed: _currentStep < 2
                        ? () => setState(() => _currentStep++)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          codeSnippet: '''YSteps(
  current: _currentStep, // 受控，结合按钮切换
  steps: const [
    YStepItem(title: '步骤一', description: '已完成'),
    YStepItem(title: '步骤二', description: '进行中'),
    YStepItem(title: '步骤三', description: '待处理'),
  ],
)''',
          params: const {
            'current': 'int — 当前进度索引 (0-indexed)',
            'steps': 'List<YStepItem> — 步骤项列表',
            'direction': 'Axis — horizontal (默认) 或 vertical',
          },
        ),
        ShowcaseSection(
          title: '竖向步骤条',
          demo: const YSteps(
            current: 1,
            direction: Axis.vertical,
            steps: [
              YStepItem(title: '提交订单', description: '2024-03-27 10:00:00'),
              YStepItem(title: '商家接单', description: '正等待商家确认'),
              YStepItem(title: '配送中', description: '骑手已取货'),
            ],
          ),
          codeSnippet: '''YSteps(
  current: 1,
  direction: Axis.vertical,
  steps: [ ... ],
)''',
        ),
      ],
    );
  }
}
