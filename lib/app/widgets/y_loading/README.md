# CommonLoading

通用加载中组件，基于 `flutter_spinkit` 提供多种样式的全屏或局部加载动画。

## 特性

- 支持自定义提示文字
- 支持自定义尺寸和颜色
- 适用于全屏覆盖层或内嵌到页面中

## 使用示例

```dart
// 作为全屏遮罩
Scaffold(
  body: Stack(
    children: [
      const MainContent(),
      if (isLoading) const CommonLoading(message: '加载中...'),
    ],
  ),
)

// 作为居中占位
Center(
  child: CommonLoading(
    size: 32,
    color: Colors.blue,
    message: '请稍候',
  ),
)
```

> 💡 **提示**：全局 Toast 式的加载遮罩请使用 `flutter_easyloading`，通过 Controller 的 `showLoading()` / `hideLoading()` 方法调用。`CommonLoading` 适用于需要内嵌在 Widget 树中的场景。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `message` | `String?` | - | 加载提示文字 |
| `size` | `double` | `40.0` | 动画图标的尺寸 |
| `color` | `Color?` | 主题色 | 动画颜色 |
