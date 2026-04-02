import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'shared_showcase.dart';

class YSpaceShowcase extends StatelessWidget {
  const YSpaceShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础间距',
          demo: YSpace(
            children: [
              YButton(text: '按钮 1', onPressed: () {}),
              YButton(text: '按钮 2', onPressed: () {}),
              YButton(text: '按钮 3', onPressed: () {}),
            ],
          ),
          codeSnippet: '''
YSpace(
  children: [
    YButton(text: '按钮 1', onPressed: () {}),
    YButton(text: '按钮 2', onPressed: () {}),
    YButton(text: '按钮 3', onPressed: () {}),
  ],
)
''',
          params: const {
            'children': 'List<Widget> - 子组件列表',
            'direction': 'Axis - horizontal (水平) 或 vertical (垂直)',
            'size': 'double - 间距大小，默认为 spacingS (8.0)',
            'wrap': 'bool - 是否换行 (仅对水平有效)',
            'alignment': 'MainAxisAlignment - 主轴对齐方式',
          },
        ),
        ShowcaseSection(
          title: '间距大小',
          demo: Column(
            children: [
              const YText('小间距 (spacingS)', type: YTextType.secondary),
              const SizedBox(height: 8),
              YSpace(
                size: YDesignTokens.spacingS,
                children: [
                   YButton(text: 'Btn', size: YButtonSize.small, onPressed: () {}),
                   YButton(text: 'Btn', size: YButtonSize.small, onPressed: () {}),
                ],
              ),
              const SizedBox(height: 16),
              const YText('大间距 (spacingL)', type: YTextType.secondary),
              const SizedBox(height: 8),
              YSpace(
                size: YDesignTokens.spacingL,
                children: [
                   YButton(text: 'Btn', size: YButtonSize.small, onPressed: () {}),
                   YButton(text: 'Btn', size: YButtonSize.small, onPressed: () {}),
                ],
              ),
            ],
          ),
          codeSnippet: '''
YSpace(
  size: YDesignTokens.spacingL,
  children: [ ... ],
)
''',
        ),
        ShowcaseSection(
          title: '垂直间距',
          demo: YSpace(
            direction: Axis.vertical,
            size: 12,
            children: [
              YButton(text: '块级按钮 1', isBlock: true, onPressed: () {}),
              YButton(text: '块级按钮 2', isBlock: true, onPressed: () {}),
            ],
          ),
          codeSnippet: '''
YSpace(
  direction: Axis.vertical,
  size: 12,
  children: [ ... ],
)
''',
        ),
        ShowcaseSection(
          title: '自动换行',
          demo: YSpace(
            wrap: true,
            size: YDesignTokens.spacingM,
            children: List.generate(8, (i) => YButton(
              text: '按钮 ${i + 1}',
              type: YButtonType.outline,
              onPressed: () {},
            )),
          ),
          codeSnippet: '''
YSpace(
  wrap: true,
  size: YDesignTokens.spacingM,
  children: [ ... ],
)
''',
        ),
      ],
    );
  }
}
