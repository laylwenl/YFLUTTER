# YScaffold 安全脚手架组件

## 功能说明

安全脚手架组件，自动处理安全区域和键盘高度遮挡问题，提供一致的页面布局体验。

## 使用方法

### 基础用法

```dart
import 'package:y_flutter/app/widgets/y_scaffold/y_scaffold.dart';

YScaffold(
  appBar: AppBar(title: const Text('页面标题')),
  body: const YourContent(),
)
```

### 完整配置

```dart
YScaffold(
  appBar: AppBar(
    title: const Text('表单页面'),
    backgroundColor: Colors.white,
  ),
  body: const YourFormContent(),
  bottomNavigationBar: const YourBottomNav(),
  resizeToAvoidBottomInset: true,
  backgroundColor: Colors.grey[100],
)
```

## 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| appBar | PreferredSizeWidget? | 否 | null | 顶部导航栏 |
| body | Widget | 是 | - | 页面内容 |
| bottomNavigationBar | Widget? | 否 | null | 底部导航栏 |
| floatingActionButton | Widget? | 否 | null | 浮动按钮 |
| resizeToAvoidBottomInset | bool? | 否 | true | 是否避开键盘 |
| backgroundColor | Color? | 否 | null | 背景色 |

## 功能特性

- ✅ **自动安全区域**：内置对刘海屏及底部导航条的安全避让。
- ✅ **智能键盘避让**：默认开启并优化了键盘弹出时的布局调整。
- ✅ **结构统一**：规范化页面层级，减少冗余代码。
- ✅ **高度兼容**：支持所有标准 Scaffold 的常用参数。

## 与原生 Scaffold 的区别

YScaffold 在其内部：
- 自动通过 `SafeArea` 确保核心内容不被遮挡。
- 默认设置 `resizeToAvoidBottomInset: true`。
- 提供了更简洁的 API 接口。

## 示例

```dart
// 在业务模块中使用
class MyPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return YScaffold(
      appBar: AppBar(title: const Text('YFlutter')),
      body: const Center(child: Text('Hello YScaffold')),
    );
  }
}
```
