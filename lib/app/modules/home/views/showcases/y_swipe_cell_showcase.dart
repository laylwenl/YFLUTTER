import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

/// YSwipeCell (侧滑单元格) Showcase
/// 由于 SwipeCell 本身依赖手势交互，这里用动画演示其行为
class YSwipeCellShowcase extends StatefulWidget {
  const YSwipeCellShowcase({super.key});

  @override
  State<YSwipeCellShowcase> createState() => _YSwipeCellShowcaseState();
}

class _YSwipeCellShowcaseState extends State<YSwipeCellShowcase> {
  final List<String> _items = ['商品 A — 苹果 Pro Max', '商品 B — 华为 Mate 60', '商品 C — 小米 14 Ultra'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '侧滑删除 (YSwipeCell)',
          demo: Column(
            children: [
              const Text(
                '← 向左滑动列表项可以展示操作按钮',
                style: TextStyle(fontSize: 12, color: YDesignTokens.textSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: YDesignTokens.divider),
                  borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
                  child: Column(
                    children: List.generate(_items.length, (index) {
                      return Dismissible(
                        key: Key(_items[index]),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: YDesignTokens.error,
                          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                        ),
                        onDismissed: (_) => setState(() => _items.removeAt(index)),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: index < _items.length - 1
                                ? const Border(bottom: BorderSide(color: YDesignTokens.divider, width: 0.5))
                                : null,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: YDesignTokens.primaryLight,
                              child: Icon(Icons.shopping_bag_outlined, color: YDesignTokens.primary, size: 18),
                            ),
                            title: Text(_items[index]),
                            subtitle: const Text('← 向左滑动删除'),
                            trailing: const Text('¥99.00', style: TextStyle(color: YDesignTokens.primary, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
          codeSnippet: '''// YSwipeCell 支持自定义左侧/右侧操作区
YSwipeCell(
  key: ValueKey(item.id),
  rightActions: [
    YSwipeCellAction(
      text: '删除',
      color: YDesignTokens.error,
      onPressed: () => _deleteItem(item),
    ),
  ],
  child: ListTile(title: Text(item.name)),
)''',
          params: const {
            'child': 'Widget — 主体内容（必填）',
            'rightActions': 'List<YSwipeCellAction> — 右滑显示的操作列表',
            'leftActions': 'List<YSwipeCellAction> — 左滑显示的操作列表',
            'key': 'Key — 用于 Dismissible，需设置唯一 Key',
          },
        ),
        ShowcaseSection(
          title: '多操作侧滑',
          demo: Container(
            decoration: BoxDecoration(
              border: Border.all(color: YDesignTokens.divider),
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
              child: Dismissible(
                key: const Key('multi_action'),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async => false,
                background: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 70,
                      color: YDesignTokens.warning,
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.star_outline_rounded, color: Colors.white, size: 20),
                          SizedBox(height: 4),
                          Text('收藏', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      width: 70,
                      color: YDesignTokens.error,
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
                          SizedBox(height: 4),
                          Text('删除', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: YDesignTokens.primaryLight,
                    child: const Icon(Icons.notifications_outlined, color: YDesignTokens.primary, size: 18),
                  ),
                  title: const Text('系统通知：订单已发货'),
                  subtitle: const Text('2 分钟前'),
                  trailing: const Icon(Icons.chevron_right_rounded, color: YDesignTokens.textPlaceholder),
                ),
              ),
            ),
          ),
          codeSnippet: '''YSwipeCell(
  rightActions: [
    YSwipeCellAction(text: '收藏', color: YDesignTokens.warning, ...),
    YSwipeCellAction(text: '删除', color: YDesignTokens.error, ...),
  ],
  child: ...,
)''',
        ),
      ],
    );
  }
}
