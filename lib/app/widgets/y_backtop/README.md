# YBacktop 回到顶部

页面滚动时显示的返回顶部按钮。

## 组件说明

YBacktop 是 Y-Design 的回到顶部组件。当页面滚动距离超过设定阈值时，按钮会以淡入动画显示在页面右下角，点击后平滑滚动回到页面顶部。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| controller | ScrollController | - | 是 | 绑定的滚动控制器 |
| visibilityHeight | double | 400.0 | 否 | 滚动距离超过此值时显示按钮 |
| bottom | double | 40.0 | 否 | 按钮距离底部的距离 |
| right | double | 24.0 | 否 | 按钮距离右侧的距离 |
| icon | IconData | Icons.arrow_upward_rounded | 否 | 按钮图标 |

## 代码示例

### 基础用法
```dart
class MyPage extends StatefulWidget {
  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView.builder(
          controller: _scrollController,
          itemCount: 100,
          itemBuilder: (context, index) => ListTile(
            title: Text('Item $index'),
          ),
        ),
        YBacktop(
          controller: _scrollController,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
```

### 自定义显示阈值
```dart
YBacktop(
  controller: _scrollController,
  visibilityHeight: 200.0, // 滚动 200px 后显示
)
```

### 自定义位置
```dart
YBacktop(
  controller: _scrollController,
  bottom: 80.0,  // 距底部 80px
  right: 16.0,   // 距右侧 16px
)
```

### 自定义图标
```dart
YBacktop(
  controller: _scrollController,
  icon: Icons.vertical_align_top,
)
```

## 使用场景

- 长列表页面
- 文章详情页
- 商品列表页
- 任何需要快速返回顶部的滚动页面

## 注意事项

- 必须配合 ScrollController 使用
- 需要放在 Stack 中作为浮层显示
- 按钮会在滚动距离小于阈值时自动隐藏
- 点击后会以 500ms 的动画平滑滚动到顶部
- 显示/隐藏动画时长为 200ms
