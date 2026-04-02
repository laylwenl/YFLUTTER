import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_backtop/y_backtop.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YBackTopShowcase extends StatefulWidget {
  const YBackTopShowcase({super.key});

  @override
  State<YBackTopShowcase> createState() => _YBackTopShowcaseState();
}

class _YBackTopShowcaseState extends State<YBackTopShowcase> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '回到顶部',
          demo: Container(
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: YDesignTokens.border),
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
            ),
            child: Stack(
              children: [
                ListView.builder(
                  controller: _scrollController,
                  itemCount: 30,
                  itemBuilder: (context, index) => ListTile(
                    leading: Icon(
                      Icons.circle,
                      size: 8,
                      color: YDesignTokens.textPlaceholder,
                    ),
                    title: Text(
                      '列表项 ${index + 1}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: YDesignTokens.textBody,
                      ),
                    ),
                    dense: true,
                  ),
                ),
                YBacktop(
                  controller: _scrollController,
                  visibilityHeight: 100,
                  bottom: 16,
                  right: 12,
                ),
              ],
            ),
          ),
          codeSnippet: '''// 基础用法：当滚动超过阈值时显示
YBacktop(
  controller: _scrollController,
  visibilityHeight: 200, // 滚动超过 200 像素后显示
  onClick: () => print('回到顶部'),
),

Stack(
  children: [
    ListView(
      controller: _scrollController,
      ...
    ),
    YBacktop(
      controller: _scrollController,
      visibilityHeight: 400, // 滚动超过此值后显示
      bottom: 40,
      right: 24,
    ),
  ],
)''',
          params: const {
            'controller': 'ScrollController — 关联的滚动控制器（必填）',
            'visibilityHeight': 'double — 滚动超过此高度后按钮出现，默认 400',
            'bottom': 'double — 按钮距底部的间距，默认 40',
            'right': 'double — 按钮距右侧的间距，默认 24',
            'icon': 'IconData — 自定义图标，默认为向上箭头',
          },
        ),
      ],
    );
  }
}
