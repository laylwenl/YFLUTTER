import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_switch/y_switch.dart';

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
// 基础用法：开关状态受控
bool _active = true;
YSwitch(
  value: _active,
  onChanged: (v) => setState(() => _active = v),
),

// 禁用状态
YSwitch(
  value: false,
  disabled: true,
  onChanged: (_) {},
),
''',
          params: const {
            'value': 'bool - 当前状态',
            'onChanged': 'ValueChanged<bool>? - 状态改变回调',
            'isDisabled': 'bool - 是否禁用',
          },
        ),
        const ShowcaseSection(
          title: '禁用状态',
          demo: Row(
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
