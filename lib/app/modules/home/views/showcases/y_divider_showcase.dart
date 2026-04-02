import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_divider/y_divider.dart';
import 'shared_showcase.dart';

class YDividerShowcase extends StatelessWidget {
  const YDividerShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础分割线',
          demo: const Column(
            children: [
              Text('段落一'),
              YDivider(),
              Text('段落二'),
            ],
          ),
          codeSnippet: '''
Column(
  children: [
    Text('段落一'),
    YDivider(),
    Text('段落二'),
  ],
)
''',
          params: const {
            'text': 'String? - 分割线中间的文本',
            'dashed': 'bool - 是否虚线',
            'thickness': 'double - 分割线厚度，默认为 1.0',
            'color': 'Color? - 分割线颜色',
            'margin': 'EdgeInsetsGeometry - 外边距',
          },
        ),
        ShowcaseSection(
          title: '带文本分割线',
          demo: const Column(
            children: [
              YDivider(text: '居中文字'),
              SizedBox(height: 16),
              YDivider(text: 'NOTICE', color: YDesignTokens.warning),
            ],
          ),
          codeSnippet: '''
YDivider(text: '居中文字'),
YDivider(text: 'NOTICE', color: YDesignTokens.warning),
''',
        ),
        ShowcaseSection(
          title: '自定义样式',
          demo: const Column(
            children: [
              YDivider(thickness: 2, color: YDesignTokens.primary),
              SizedBox(height: 16),
              YDivider(margin: EdgeInsets.symmetric(vertical: 48), text: '宽间距'),
            ],
          ),
          codeSnippet: '''
YDivider(thickness: 2, color: YDesignTokens.primary),
YDivider(margin: EdgeInsets.symmetric(vertical: 48), text: '宽间距'),
''',
        ),
      ],
    );
  }
}
