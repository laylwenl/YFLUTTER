# YListView 通用列表视图

## 功能说明

通用列表视图组件，深度集成了下拉刷新（Refresh）、上拉加载（Load More）以及空状态（Empty State）管理。旨在统一全应用的列表展示逻辑与视觉体验。

## 使用方法

### 基础用法

```dart
import 'package:y_flutter/app/widgets/y_list_view/y_list_view.dart';

YListView(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text(items[index]),
    );
  },
  onRefresh: () async {
    // 异步刷新逻辑
  },
  onLoadMore: () async {
    // 异步加载更多逻辑
  },
)
```

### 配合 Riverpod 使用

```dart
// 定义 Provider
@riverpod
class MyListNotifier extends _$MyListNotifier {
  @override
  MyListState build() => MyListState(items: []);
  
  Future<void> refresh() async { ... }
  Future<void> loadMore() async { ... }
}

// 在 Widget 中使用
class MyListView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myListNotifierProvider);

    return YListView(
      itemCount: state.items.length,
      itemBuilder: (context, index) => ItemWidget(state.items[index]),
      isLoading: state.isLoading,
      hasMore: state.hasMore,
      onRefresh: () => ref.read(myListNotifierProvider.notifier).refresh(),
      onLoadMore: () => ref.read(myListNotifierProvider.notifier).loadMore(),
      emptyWidget: const Center(child: Text('暂无数据')),
    );
  }
}
```

## 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| itemCount | int | 是 | - | 列表总项数 |
| itemBuilder | IndexedWidgetBuilder | 是 | - | 单项构建器 |
| onRefresh | Future<void> Function()? | 否 | null | 下拉刷新回调（返回 Future 以控制进度显示） |
| onLoadMore | Future<void> Function()? | 否 | null | 上拉加载回调 |
| hasMore | bool | 否 | true | 是否还有下一页数据 |
| isLoading | bool | 否 | false | 初始加载或刷新状态指示 |
| emptyWidget | Widget? | 否 | null | 数据为空时显示的自定义组件 |
| separatorBuilder | IndexedWidgetBuilder? | 否 | null | 列表项之间的分割线构建器 |

## 功能特性

- ✅ **自动生命周期管理**：内置加载状态转换逻辑。
- ✅ **高度可定制**：支持完全自定义的下拉刷新头和加载更多脚（基于 `easy_refresh`）。
- ✅ **性能优化**：采用 `Sliver` 模式，支持大数据量下的流畅滚动。
- ✅ **响应式设计**：配合 Riverpod 可实现极致的数据驱动体验。

## 示例建议

建议在 `lib/app/modules/*/views/` 目录下参考具体的列表类页面实现。
鼓舞人心的演示可以在 [SHOWCASE](https://y-flutter.docs/showcase/list_view) 中找到。
