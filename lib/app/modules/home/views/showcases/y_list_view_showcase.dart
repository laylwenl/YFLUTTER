import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

/// YListView 的简化演示
/// 真实 YListView 依赖 EasyRefresh，在 Showcase 中用简化版展示其能力
class YListViewShowcase extends StatefulWidget {
  const YListViewShowcase({super.key});

  @override
  State<YListViewShowcase> createState() => _YListViewShowcaseState();
}

class _YListViewShowcaseState extends State<YListViewShowcase> {
  final List<String> _items = List.generate(8, (i) => '列表项 ${i + 1}');
  bool _isLoading = false;

  Future<void> _refresh() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _items.clear();
      _items.addAll(List.generate(8, (i) => '刷新后项目 ${i + 1}'));
      _isLoading = false;
    });
  }

  Future<void> _loadMore() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() {
      final len = _items.length;
      _items.addAll(List.generate(4, (i) => '更多项目 ${len + i + 1}'));
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '列表视图 (YListView)',
          demo: Column(
            children: [
              Container(
                height: 360,
                decoration: BoxDecoration(
                  border: Border.all(color: YDesignTokens.divider),
                  borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.separated(
                      itemCount: _items.length + (_isLoading ? 1 : 0),
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        if (index == _items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          );
                        }
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: YDesignTokens.primaryLight,
                            child: Text('${index + 1}', style: const TextStyle(color: YDesignTokens.primary, fontSize: 13)),
                          ),
                          title: Text(_items[index]),
                          subtitle: const Text('副标题内容', style: TextStyle(fontSize: 12)),
                          trailing: const Icon(Icons.chevron_right_rounded, color: YDesignTokens.textPlaceholder),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '↑ 下拉刷新列表数据',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: YDesignTokens.textSecondary),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _loadMore,
                child: const Text('模拟加载更多 →'),
              ),
            ],
          ),
          codeSnippet: '''
// YListView 封装了下拉刷新和上拉加载逻辑
YListView(
  itemCount: _items.length, // 展示的列表项总数
  isLoading: _isLoading,    // 是否处于首次加载状态
  hasMore: _hasMore,        // 是否还有更多数据（决定底部的加载文案）
  isEmpty: _items.isEmpty,  // 是否为空，若为 true 则自动展示空状态页面
  onRefresh: () async {
    // 异步执行下拉刷新动作
    await _fetchData();
  },
  onLoadMore: () async {
    // 异步执行上拉加载更多动作
    await _fetchMore();
  },
  itemBuilder: (context, index) {
    // 构建单行列表项
    return ListTile(
      title: Text(_items[index]),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
    );
  },
)''',
          params: const {
            'itemCount': 'int — 列表总项数（必填）',
            'isLoading': 'bool — 是否首次加载中（必填）',
            'hasMore': 'bool — 是否还有更多数据（必填）',
            'isEmpty': 'bool — 列表是否为空（必填）',
            'itemBuilder': 'IndexedWidgetBuilder — 列表项构建器（必填）',
            'onRefresh': 'Future<void> Function() — 下拉刷新回调（必填）',
            'onLoadMore': 'Future<void> Function() — 上拉加载回调（必填）',
            'emptyText': 'String — 空状态文字，默认"暂无数据"',
          },
        ),
      ],
    );
  }
}
