import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_stepper/y_stepper.dart'; // YRate is defined here
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YRateShowcase extends StatefulWidget {
  const YRateShowcase({super.key});

  @override
  State<YRateShowcase> createState() => _YRateShowcaseState();
}

class _YRateShowcaseState extends State<YRateShowcase> {
  double _rateVal = 3.5;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础评分 (YRate)',
          demo: Column(
            children: [
              YRate(
                value: _rateVal,
                onChanged: (v) {
                  setState(() => _rateVal = v);
                  YToast.show(context, message: '评分: $v');
                },
              ),
              const SizedBox(height: 16),
              const YRate(
                value: 4.0,
                isDisabled: true,
                size: 16.0,
              ),
            ],
          ),
          codeSnippet: '''
YRate(
  value: _val,
  onChanged: (v) => setState(() => _val = v),
)
''',
          params: const {
            'value': 'double - 当前分值',
            'count': 'int - 总分值 (默认 5)',
            'size': 'double - 图标大小',
            'isDisabled': 'bool - 是否只读',
          },
        ),
      ],
    );
  }
}
