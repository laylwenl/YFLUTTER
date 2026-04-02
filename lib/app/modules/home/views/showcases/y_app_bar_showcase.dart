import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_app_bar/y_app_bar.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YAppBarShowcase extends StatelessWidget {
  const YAppBarShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础导航栏',
          demo: ClipRRect(
            borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
            child: Column(
              children: [
                YAppBar(title: '页面标题'),
                const SizedBox(height: 8),
                YAppBar(title: '居左标题', centerTitle: false),
              ],
            ),
          ),
          codeSnippet: '''// 在 Scaffold 或 YScaffold 中使用
YScaffold(
  appBar: YAppBar(title: '页面标题'),
  body: ...,
)''',
          params: const {
            'title': 'String — 标题文字（必填）',
            'showLeading': 'bool — 是否显示返回按钮，默认 true',
            'centerTitle': 'bool — 标题居中，默认 true',
            'actions': 'List<Widget>? — 右侧操作按钮',
            'glassEffect': 'bool — 毛玻璃效果，默认 false',
            'elevation': 'double — 阴影高度，默认 0',
          },
        ),
        ShowcaseSection(
          title: '带操作按钮',
          demo: ClipRRect(
            borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
            child: YAppBar(
              title: '购物车',
              actions: [
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          codeSnippet: '''
// 基础导航栏：自动处理返回按钮
YAppBar(
  title: '页面标题',
  actions: [
    YIconButton(Icons.search, onPressed: () {}),
    YIconButton(Icons.more_horiz, onPressed: () {}),
  ],
),

// 居中标题与沉浸式背景
YAppBar(
  title: '个人中心',
  centerTitle: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
),
''',
        ),
        ShowcaseSection(
          title: '自定义颜色',
          demo: ClipRRect(
            borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
            child: YAppBar(
              title: '专属活动',
              backgroundColor: YDesignTokens.primary,
            ),
          ),
          codeSnippet: '''YAppBar(
  title: '专属活动',
  backgroundColor: YDesignTokens.primary,
)''',
        ),
      ],
    );
  }
}
