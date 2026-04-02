# YFab 悬浮按钮

悬浮操作按钮组件。

## 组件说明

YFab 是 Y-Design 的悬浮按钮组件。用于页面主要操作的快捷入口。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| onPressed | VoidCallback | - | 是 | 点击回调 |
| icon | IconData | - | 是 | 图标 |
| backgroundColor | Color | YDesignTokens.primary | 否 | 背景颜色 |
| foregroundColor | Color | Colors.white | 否 | 前景颜色 |
| heroTag | Object? | null | 否 | Hero 动画标签 |

## 代码示例

### 基础用法
```dart
YFab(
  icon: Icons.add,
  onPressed: () {
    // 添加操作
  },
)
```

### 自定义颜色
```dart
YFab(
  icon: Icons.edit,
  backgroundColor: Colors.green,
  foregroundColor: Colors.white,
  onPressed: () {
    // 编辑操作
  },
)
```

### 在 Scaffold 中使用
```dart
Scaffold(
  body: Container(),
  floatingActionButton: YFab(
    icon: Icons.add,
    onPressed: () {
      // 添加操作
    },
  ),
)
```

## 使用场景

- 添加新内容
- 快速操作入口
- 编辑功能
- 主要操作按钮

## 注意事项

- 通常放置在页面右下角
- 一个页面建议只有一个悬浮按钮
- 图标应清晰表达操作意图
