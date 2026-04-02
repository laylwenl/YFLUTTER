import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_popup_menu/y_popup_menu.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YPopupMenuShowcase extends StatefulWidget {
  const YPopupMenuShowcase({super.key});

  @override
  State<YPopupMenuShowcase> createState() => _YPopupMenuShowcaseState();
}

class _YPopupMenuShowcaseState extends State<YPopupMenuShowcase> {
  final GlobalKey _anchorKey1 = GlobalKey();
  final GlobalKey _anchorKey2 = GlobalKey();
  String _lastSelected = '—';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础弹出菜单',
          demo: Column(
            children: [
              Text(
                '上次选中：$_lastSelected',
                style: const TextStyle(fontSize: 13, color: YDesignTokens.textSecondary),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                key: _anchorKey1,
                onTap: () => YPopupMenu.show(
                  context: context,
                  anchorKey: _anchorKey1,
                  items: const ['编辑', '复制', '分享', '删除'],
                  onItemTap: (index, item) => setState(() => _lastSelected = item),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: YDesignTokens.primary),
                    borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('点击弹出菜单', style: TextStyle(color: YDesignTokens.primary)),
                      SizedBox(width: 4),
                      Icon(Icons.expand_more_rounded, color: YDesignTokens.primary, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
          codeSnippet: '''final _anchorKey = GlobalKey();

// 触发区域
GestureDetector(
  key: _anchorKey,
  onTap: () => YPopupMenu.show(
    context: context,
    anchorKey: _anchorKey,
    items: ['编辑', '复制', '删除'],
    onItemTap: (index, item) => print(item),
  ),
  child: ...,
)''',
          params: const {
            'context': 'BuildContext — 上下文（必填）',
            'anchorKey': 'GlobalKey — 锚点 Widget 的 key（必填）',
            'items': 'List<String> — 菜单项文字列表（必填）',
            'onItemTap': 'Function(int, String) — 点击回调（必填）',
            'width': 'double — 菜单宽度，默认 120',
            'showArrow': 'bool — 是否显示箭头，默认 true',
            'showDivider': 'bool — 是否显示分割线，默认 true',
          },
        ),
        ShowcaseSection(
          title: '无箭头自定义样式',
          demo: GestureDetector(
            key: _anchorKey2,
            onTap: () => YPopupMenu.show(
              context: context,
              anchorKey: _anchorKey2,
              items: const ['📷 拍照', '🖼️ 从相册选择', '📁 选择文件'],
              onItemTap: (index, item) => setState(() => _lastSelected = item),
              showArrow: false,
              width: 160,
              borderRadius: 12,
            ),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: YDesignTokens.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
            ),
          ),
          codeSnippet: '''
// 基础气泡菜单：点击触发，弹出选项
YPopupMenu(
  items: const [
    YPopupMenuItem(label: '复制', icon: Icons.copy),
    YPopupMenuItem(label: '收藏', icon: Icons.star_border),
    YPopupMenuItem(label: '举报', isDanger: true),
  ],
  onSelected: (val) => print('选择了: \$val'),
  child: Icon(Icons.more_vert),
),
''',
        ),
      ],
    );
  }
}
