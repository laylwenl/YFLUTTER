import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'shared_showcase.dart';

class YButtonShowcase extends StatelessWidget {
  const YButtonShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '按钮类型',
          demo: YSpace(
            wrap: true,
            children: [
              YButton(text: '主要按钮', type: YButtonType.primary, onPressed: () {}),
              YButton(text: '次要按钮', type: YButtonType.outline, onPressed: () {}),
              YButton(text: '普通按钮', type: YButtonType.text, onPressed: () {}),
              YButton(text: '危险按钮', type: YButtonType.danger, onPressed: () {}),
            ],
          ),
          codeSnippet: '''
YSpace(
  wrap: true,
  children: [
    YButton(text: '主要按钮', type: YButtonType.primary, onPressed: () {}),
    YButton(text: '次要按钮', type: YButtonType.outline, onPressed: () {}),
    YButton(text: '普通按钮', type: YButtonType.text, onPressed: () {}),
    YButton(text: '危险按钮', type: YButtonType.danger, onPressed: () {}),
  ],
)
''',
          params: const {
            'text': 'String - 按钮显示的文字',
            'type': 'YButtonType - primary, outline, text, danger',
            'onPressed': 'VoidCallback? - 点击回调，若为空则按钮禁用',
          },
        ),
        ShowcaseSection(
          title: '按钮尺寸',
          demo: YSpace(
            wrap: true,
            children: [
              YButton(text: '大尺寸', size: YButtonSize.large, onPressed: () {}),
              YButton(text: '默认尺寸', size: YButtonSize.medium, onPressed: () {}),
              YButton(text: '小尺寸', size: YButtonSize.small, onPressed: () {}),
            ],
          ),
          codeSnippet: '''
YSpace(
  wrap: true,
  children: [
    YButton(text: '大尺寸', size: YButtonSize.large, onPressed: () {}),
    YButton(text: '默认尺寸', size: YButtonSize.medium, onPressed: () {}),
    YButton(text: '小尺寸', size: YButtonSize.small, onPressed: () {}),
  ],
)
''',
          params: const {
            'size': 'YButtonSize - large, medium, small',
          },
        ),
        ShowcaseSection(
          title: '加载状态',
          demo: YSpace(
            wrap: true,
            children: [
              YButton(text: '加载中', type: YButtonType.primary, isLoading: true, onPressed: () {}),
              YButton(text: '加载中', type: YButtonType.outline, isLoading: true, onPressed: () {}),
              YButton(text: '加载中', isLoading: true, onPressed: () {}),
            ],
          ),
          codeSnippet: '''
YSpace(
  wrap: true,
  children: [
    YButton(text: '加载中', type: YButtonType.primary, isLoading: true, onPressed: () {}),
    YButton(text: '加载中', type: YButtonType.outline, isLoading: true, onPressed: () {}),
    YButton(text: '加载中', isLoading: true, onPressed: () {}),
  ],
)
''',
          params: const {
            'isLoading': 'bool - 是否显示加载图标',
          },
        ),
      ],
    );
  }
}
