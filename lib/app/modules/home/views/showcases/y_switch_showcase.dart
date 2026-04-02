import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_input_number/y_input_number.dart'; // Contains YSwitch
import 'shared_showcase.dart';

class YSwitchShowcase extends StatefulWidget {
  const YSwitchShowcase({super.key});

  @override
  State<YSwitchShowcase> createState() => _YSwitchShowcaseState();
}

class _YSwitchShowcaseState extends State<YSwitchShowcase> {
  bool _val1 = true;
  bool _val2 = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础开关 (YSwitch)',
          demo: Row(
            children: [
              YSwitch(
                value: _val1,
                onChanged: (v) => setState(() => _val1 = v),
              ),
              const SizedBox(width: 24),
              YSwitch(
                value: _val2,
                onChanged: (v) => setState(() => _val2 = v),
              ),
            ],
          ),
          codeSnippet: '''
YSwitch(
  value: _val,
  onChanged: (v) => setState(() => _val = v),
)
''',
          params: const {
            'value': 'bool - 当前状态',
            'onChanged': 'ValueChanged<bool>? - 状态改变回调',
            'isDisabled': 'bool - 是否禁用',
          },
        ),
        ShowcaseSection(
          title: '禁用状态',
          demo: const Row(
            children: [
              YSwitch(value: true, isDisabled: true),
              SizedBox(width: 24),
              YSwitch(value: false, isDisabled: true),
            ],
          ),
        ),
      ],
    );
  }
}
