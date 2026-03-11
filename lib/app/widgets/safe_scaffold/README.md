# SafeScaffold 安全脚手架组件

## 功能说明

安全脚手架组件，自动处理安全区域和键盘遮挡问题。

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/safe_scaffold/safe_scaffold.dart';

SafeScaffold(
  appBar: AppBar(title: Text('页面标题')),
  body: YourContent(),
)
```

### 完整配置

```dart
SafeScaffold(
  appBar: AppBar(
    title: Text('表单页面'),
    backgroundColor: Colors.white,
  ),
  body: YourFormContent(),
  bottomNavigationBar: YourBottomNav(),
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

- ✅ 自动处理安全区域（刘海屏、底部横条）
- ✅ 自动避开键盘遮挡
- ✅ 统一的页面结构
- ✅ 兼容所有Scaffold参数

## 与 Scaffold 的区别

SafeScaffold 在 Scaffold 基础上：
- 自动包裹 SafeArea
- 默认开启 resizeToAvoidBottomInset
- 提供更好的键盘处理

## 示例

```dart
// 表单页面
class FormPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: AppBar(title: Text('填写表单')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(labelText: '姓名'),
            ),
            TextField(
              decoration: InputDecoration(labelText: '手机号'),
            ),
            // 更多表单项...
          ],
        ),
      ),
    );
  }
}

// 带底部导航的页面
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeScaffold(
      appBar: AppBar(title: Text('首页')),
      body: YourContent(),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
```
