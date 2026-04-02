import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_search_bar/y_search_bar.dart'; // YSlider is here
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YSliderShowcase extends StatefulWidget {
  const YSliderShowcase({super.key});

  @override
  State<YSliderShowcase> createState() => _YSliderShowcaseState();
}

class _YSliderShowcaseState extends State<YSliderShowcase> {
  double _val = 30.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '连续滑块 (YSlider)',
          demo: Column(
            children: [
              Text('当前值: \${_val.toInt()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              YSlider(
                value: _val,
                min: 0,
                max: 100,
                onChanged: (v) => setState(() => _val = v),
              ),
            ],
          ),
          codeSnippet: '''YSlider(
  value: _val,
  min: 0,
  max: 100,
  onChanged: (v) => setState(() => _val = v),
)''',
          params: const {
            'value': 'double — 当前进度值（必填）',
            'min': 'double — 最小值，默认 0.0',
            'max': 'double — 最大值，默认 100.0',
            'onChanged': 'ValueChanged<double>? — 改变回调',
            'activeColor': 'Color? — 已激活部分的颜色',
          },
        ),
      ],
    );
  }
}
