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
            'fontSize': 'double? — 字号，默认 16',
            'textColor': 'Color? — 文字颜色',
            'underlineWidth': 'double? — 下划线宽度，默认 40',
            'underlineHeight': 'double? — 下划线高度，默认 4',
            'trailing': 'Widget? — 右侧插槽（如"查看更多"按钮）',
          },
        ),
        ShowcaseSection(
          title: '带右侧内容',
          demo: YSectionTitle(
            title: '最新消息',
            trailing: GestureDetector(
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
  trailing: TextButton(
    onPressed: () {},
    child: Text('查看更多'),
  ),
)''',
        ),
        ShowcaseSection(
          title: '自定义样式',
          demo: const YSectionTitle(
            title: '专属推荐',
            fontSize: 20,
            underlineWidth: 60,
            underlineHeight: 5,
            gradientStartColor: Color(0xFFFF6B35),
            gradientEndColor: Color(0xFFFFD700),
          ),
          codeSnippet: '''YSectionTitle(
  title: '专属推荐',
  fontSize: 20,
  underlineWidth: 60,
  gradientStartColor: Color(0xFFFF6B35),
  gradientEndColor: Color(0xFFFFD700),
)''',
        ),
      ],
    );
  }
}
