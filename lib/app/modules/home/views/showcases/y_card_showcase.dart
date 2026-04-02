import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_card/y_card.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'shared_showcase.dart';

class YCardShowcase extends StatelessWidget {
  const YCardShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础卡片',
          demo: const YCard(
            child: Text('这是一个基础卡片内容，默认带有边框和圆角。'),
          ),
          codeSnippet: '''
YCard(
  child: Text('基础卡片内容'),
)
''',
          params: const {
            'child': 'Widget - 卡片主要内容',
            'title': 'String? - 卡片标题',
            'extra': 'Widget? - 右侧额外操作区域',
            'showBorder': 'bool - 是否显示边框',
            'shadow': 'bool - 是否显示投影',
            'padding': 'EdgeInsetsGeometry? - 内边距',
            'footer': 'Widget? - 底部操作栏',
          },
        ),
        ShowcaseSection(
          title: '带标题与操作',
          demo: YCard(
            title: '订单详情',
            extra: YLink('查看更多', onTap: () {}),
            child: const Text('订单编号：202403270001\n下单时间：2024-03-27 10:00'),
          ),
          codeSnippet: '''
YCard(
  title: '订单详情',
  extra: YLink('查看更多', onTap: () {}),
  child: Text('内容...'),
)
''',
        ),
        ShowcaseSection(
          title: '底部操作栏与阴影',
          demo: YCard(
            shadow: true,
            title: '卡片标题',
            footer: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  YButton(text: '取消', type: YButtonType.text, size: YButtonSize.small, onPressed: () {}),
                  const SizedBox(width: 8),
                  YButton(text: '确认', size: YButtonSize.small, onPressed: () {}),
                ],
              ),
            ),
            child: const Text('带有底部操作按钮的卡片，并开启了投影效果。'),
          ),
          codeSnippet: '''
YCard(
  shadow: true,
  footer: Row( ... ),
  child: Text('内容...'),
)
''',
        ),
        ShowcaseSection(
          title: '区块标题 (YSectionTitle)',
          demo: const Column(
            children: [
              YSectionTitle(title: '标准区块标题'),
              YCard(child: Text('区块内容区域')),
            ],
          ),
          codeSnippet: '''
YSectionTitle(title: '标准区块标题'),
YCard(child: Text('区块内容区域')),
''',
        ),
      ],
    );
  }
}
