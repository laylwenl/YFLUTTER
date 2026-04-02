# CustomLoading

基于 Material `CircularProgressIndicator` 的轻量自定义加载动画组件。

## 与 CommonLoading 的区别

| | `CustomLoading` | `CommonLoading` |
|---|---|---|
| 依赖 | 纯 Flutter 原生 | `flutter_spinkit` |
| 风格 | Material 圆形进度条 | 多种 Spinkit 动画 |
| 适用 | 轻量内嵌场景 | 视觉效果丰富的场景 |

## 使用示例

```dart
// 简单的内嵌加载
const CustomLoading()

// 带文字提示
CustomLoading(
  message: '正在提交...',
  size: 32,
  color: Colors.white,
)

// 在按钮加载状态中使用
ElevatedButton(
  onPressed: isLoading ? null : onSubmit,
  child: isLoading
      ? const CustomLoading(size: 20, color: Colors.white)
      : const Text('提交'),
)
```

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `message` | `String?` | - | 加载提示文字 |
| `size` | `double` | `40.0` | 进度圆圈的尺寸 |
| `color` | `Color?` | 主题色 | 进度圆圈颜色 |
