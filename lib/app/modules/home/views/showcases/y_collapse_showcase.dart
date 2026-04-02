import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_collapse/y_collapse.dart';
import 'shared_showcase.dart';

class YCollapseShowcase extends StatelessWidget {
  const YCollapseShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础折叠面板',
          demo: YCollapse(
            defaultActiveKeys: const ['1'],
            items: [
              YCollapseItem(
                keyName: '1',
                title: '面板一（默认展开）',
                content: const Text('这是面板一的内容区域，可以放置任意的 Widget 内容，支持文字、图片、列表等。'),
              ),
              YCollapseItem(
                keyName: '2',
                title: '面板二',
                content: const Text('这是面板二的内容，点击标题展开或折叠。'),
              ),
              YCollapseItem(
                keyName: '3',
                title: '面板三（已禁用）',
                disabled: true,
                content: const Text('此面板已被禁用，无法展开。'),
              ),
            ],
          ),
          codeSnippet: '''YCollapse(
  defaultActiveKeys: const ['1'], // 默认展开的面板
  items: [
    YCollapseItem(
      keyName: '1',
      title: '面板一',
      content: Text('内容'),
    ),
    YCollapseItem(
      keyName: '3',
      title: '已禁用面板',
      disabled: true,
      content: Text('内容'),
    ),
  ],
)''',
          params: const {
            'items': 'List<YCollapseItem> — 面板项列表（必填）',
            'accordion': 'bool — 手风琴模式（同时只展开一个），默认 false',
            'defaultActiveKeys': 'List<String> — 默认展开的面板 key 列表',
            'onChange': 'ValueChanged<List<String>>? — 展开/关闭变化回调',
          },
        ),
        ShowcaseSection(
          title: '手风琴模式',
          demo: YCollapse(
            accordion: true,
            onChange: (keys) => debugPrint('当前展开项: $keys'),
            items: [
              YCollapseItem(
                keyName: 'a',
                title: '什么是 YFlutter？',
                content: const Text('YFlutter 是一套基于 Flutter 的企业级 UI 组件库，覆盖导航、展示、数据录入等场景。'),
              ),
              YCollapseItem(
                keyName: 'b',
                title: '如何安装使用？',
                content: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('1. 在 pubspec.yaml 中添加依赖'),
                    Text('2. 运行 flutter pub get'),
                    Text('3. import 对应的组件文件'),
                  ],
                ),
              ),
            ],
          ),
          codeSnippet: '''YCollapse(
  accordion: true,
  onChange: (keys) => print(keys),
  items: [ ... ],
)''',
        ),
        ShowcaseSection(
          title: '自定义右侧内容',
          demo: YCollapse(
            items: [
              YCollapseItem(
                keyName: 'r1',
                title: '带状态标签',
                rightContent: const Badge(label: Text('NEW')),
                content: const Text('支持在右侧添加任意 Widget，如状态标签、开关等。'),
              ),
              YCollapseItem(
                keyName: 'r2',
                title: '带图标',
                rightContent: const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                content: const Text('右侧内容可以增强展示效果。'),
              ),
            ],
          ),
          codeSnippet: '''YCollapseItem(
  title: '带状态',
  rightContent: Badge(label: Text('NEW')),
  content: ...,
)''',
        ),
      ],
    );
  }
}
