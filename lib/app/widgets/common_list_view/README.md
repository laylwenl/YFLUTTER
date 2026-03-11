# CommonListView 通用列表视图

## 功能说明

通用列表视图组件，支持下拉刷新、上拉加载更多、空状态等功能。

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/common_list_view/common_list_view.dart';

CommonListView(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text(items[index]),
    );
  },
  onRefresh: () async {
    // 刷新数据
  },
  onLoadMore: () async {
    // 加载更多
  },
)
```

### 完整配置

```dart
CommonListView(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return YourItemWidget(items[index]);
  },
  onRefresh: () async {
    await controller.refresh();
  },
  onLoadMore: () async {
    await controller.loadMore();
  },
  hasMore: controller.hasMore.value,
  isLoading: controller.isLoading.value,
  emptyWidget: Center(
    child: Text('暂无数据'),
  ),
  separatorBuilder: (context, index) {
    return Divider(height: 1);
  },
)
```

## 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| itemCount | int | 是 | - | 列表项数量 |
| itemBuilder | IndexedWidgetBuilder | 是 | - | 列表项构建器 |
| onRefresh | Future<void> Function()? | 否 | null | 下拉刷新回调 |
| onLoadMore | Future<void> Function()? | 否 | null | 上拉加载回调 |
| hasMore | bool | 否 | true | 是否还有更多数据 |
| isLoading | bool | 否 | false | 是否正在加载 |
| emptyWidget | Widget? | 否 | null | 空状态组件 |
| separatorBuilder | IndexedWidgetBuilder? | 否 | null | 分隔符构建器 |

## 功能特性

- ✅ 下拉刷新
- ✅ 上拉加载更多
- ✅ 空状态展示
- ✅ 加载状态指示
- ✅ 自定义分隔符
- ✅ 滚动性能优化

## 示例

```dart
class MyListView extends StatelessWidget {
  final controller = Get.find<MyController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() => CommonListView(
      itemCount: controller.items.length,
      itemBuilder: (context, index) {
        final item = controller.items[index];
        return ListTile(
          title: Text(item.title),
          subtitle: Text(item.description),
        );
      },
      onRefresh: controller.refresh,
      onLoadMore: controller.loadMore,
      hasMore: controller.hasMore.value,
      isLoading: controller.isLoading.value,
      emptyWidget: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('暂无数据'),
          ],
        ),
      ),
    ));
  }
}
```
