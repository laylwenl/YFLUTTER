import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_section_title/y_section_title.dart';

import 'shared_showcase.dart';

class YSectionTitleShowcase extends StatelessWidget {
  const YSectionTitleShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础标题',
          demo: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YSectionTitle(title: '推荐商品'),
              SizedBox(height: 20),
              YSectionTitle(title: '热门分类'),
            ],
          ),
          codeSnippet: '''YSectionTitle(title: '推荐商品')''',
          params: const {
            'title': 'String — 标题文字（必填）',
            'subTitle': 'String? — 副标题',
            'extra': 'Widget? — 右侧插槽（如"查看更多"按钮）',
            'showMarker': 'bool — 是否显示左侧标记，默认 true',
          },
        ),
        ShowcaseSection(
          title: '带右侧内容',
          demo: YSectionTitle(
            title: '最新消息',
            extra: GestureDetector(
              onTap: () {},
              child: const Row(
                children: [
                  Text('查看更多', style: TextStyle(fontSize: 13, color: Color(0xFF1677FF))),
                  Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF1677FF)),
                ],
              ),
            ),
          ),
          codeSnippet: '''YSectionTitle(
  title: '最新消息',
  extra: TextButton(
    onPressed: () {},
    child: Text('查看更多'),
  ),
)''',
        ),
        ShowcaseSection(
          title: '自定义样式',
          demo: const YSectionTitle(
            title: '专属推荐',
            subTitle: '为您精选',
          ),
          codeSnippet: '''
// 基础区块标题：带有左侧主色装饰条
YSectionTitle(
  title: '今日推荐',
  showBar: true,
),

// 带有子标题和右侧操作
YSectionTitle(
  title: '分类列表',
  subTitle: '查看所有 48 个分类',
  extra: YLink(text: '查看全部', onClick: () {}),
),
''',
        ),
      ],
    );
  }
}
