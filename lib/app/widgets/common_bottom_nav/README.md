# CommonBottomNav 通用底部导航栏

## 功能说明

通用底部导航栏组件，提供统一的底部导航UI和导航逻辑。

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/common_bottom_nav/common_bottom_nav.dart';

CommonBottomNav(
  currentIndex: 0,
  onTap: (index) {
    print('切换到: $index');
  },
)
```

### 配合 BottomNavMixin 使用

```dart
class YourController extends GetxController with BottomNavMixin {
  // BottomNavMixin 提供了 currentTabIndex 和 changeTab 方法
}

class YourView extends GetView<YourController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: YourContent(),
      bottomNavigationBar: Obx(
        () => CommonBottomNav(
          currentIndex: controller.currentTabIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }
}
```

## 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| currentIndex | int | 是 | 当前选中的索引 |
| onTap | Function(int) | 是 | 点击回调 |

## BottomNavMixin

提供统一的底部导航逻辑：

- `currentTabIndex` - 当前选中的索引（响应式）
- `changeTab(int index)` - 切换导航
- `resetTabIndex()` - 重置索引

## 导航项

- 首页 (index: 0)
- 我的 (index: 1)

## 示例

```dart
class HomeController extends GetxController with BottomNavMixin {}

class HomeView extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('首页')),
      bottomNavigationBar: Obx(
        () => CommonBottomNav(
          currentIndex: controller.currentTabIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }
}
```
