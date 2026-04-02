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
// 基础分割线
YDivider(),

// 带文本的分割线 (居中)
YDivider(text: '分割线内容'),

// 带文本的分割线 (左侧)
YDivider(
  text: '左侧标题',
  contentPlacement: YDividerContentPlacement.left,
),

// 垂直分割线
IntrinsicHeight(
  child: Row(
    children: [
      Text('选项一'),
      YDivider(direction: Axis.vertical),
      Text('选项二'),
    ],
  ),
),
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
