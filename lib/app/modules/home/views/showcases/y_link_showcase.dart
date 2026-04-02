import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YLinkShowcase extends StatelessWidget {
  const YLinkShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础链接 (YLink)',
          demo: Wrap(
            spacing: 20,
            children: [
              YLink('默认链接', onTap: () {}),
              YLink('成功色链接', color: YDesignTokens.success, onTap: () {}),
              YLink('警告色链接', color: YDesignTokens.warning, onTap: () {}),
              YLink('危险色链接', color: YDesignTokens.error, onTap: () {}),
            ],
          ),
          codeSnippet: '''
YLink('默认链接', onTap: () {}),
YLink('自定义颜色', color: Colors.blue, onTap: () {}),
''',
          params: const {
            'text': 'String — 链接文字 (第一位必填参数)',
            'onTap': 'VoidCallback? — 点击回调',
            'color': 'Color? — 文字颜色',
            'fontSize': 'double? — 字体大小',
            'underline': 'bool — 是否展示下划线，默认 false',
          },
        ),
        ShowcaseSection(
          title: '带下划线的链接',
          demo: YLink('带下划线的链接', underline: true, onTap: () {}),
          codeSnippet: "YLink('链接内容', underline: true, onTap: () {})",
        ),
      ],
    );
  }
}
