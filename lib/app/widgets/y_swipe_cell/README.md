# YSwipeCell 滑动单元格

可滑动的单元格组件，支持左右滑动显示操作按钮。

## 组件说明

YSwipeCell 是 Y-Design 的滑动单元格组件。用于列表项的滑动操作，常见于删除、编辑等场景。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| child | Widget | - | 是 | 单元格内容 |
| leftActions | List\<YSwipeAction\>? | null | 否 | 左滑显示的操作按钮 |
| rightActions | List\<YSwipeAction\>? | null | 否 | 右滑显示的操作按钮 |

## YSwipeAction 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| label | String? | null | 否 | 按钮文字 |
| icon | IconData? | null | 否 | 按钮图标 |
| backgroundColor | Color? | YDesignTokens.error | 否 | 背景颜色 |
| onTap | VoidCallback? | null | 否 | 点击回调 |

## 代码示例

### 基础用法
```dart
YSwipeCell(
  child: ListTile(
    title: Text('向左滑动查看操作'),
  ),
  rightActions: [
    YSwipeAction(
      label: '删除',
      backgroundColor: Colors.red,
      onTap: () {
        print('删除');
      },
    ),
  ],
)
```

### 多个操作按钮
```dart
YSwipeCell(
  child: ListTile(
    title: Text('消息内容'),
  ),
  rightActions: [
    YSwipeAction(
      label: '标记',
      icon: Icons.flag,
      backgroundColor: Colors.orange,
      onTap: () {},
    ),
    YSwipeAction(
      label: '删除',
      icon: Icons.delete,
      backgroundColor: Colors.red,
      onTap: () {},
    ),
  ],
)
```

### 左右滑动
```dart
YSwipeCell(
  child: ListTile(
    title: Text('双向滑动'),
  ),
  leftActions: [
    YSwipeAction(
      label: '收藏',
      icon: Icons.star,
      backgroundColor: Colors.blue,
      onTap: () {},
    ),
  ],
  rightActions: [
    YSwipeAction(
      label: '删除',
      icon: Icons.delete,
      backgroundColor: Colors.red,
      onTap: () {},
    ),
  ],
)
```

## 使用场景

- 消息列表删除
- 邮件操作
- 待办事项管理
- 任何需要滑动操作的列表

## 注意事项

- 每个操作按钮宽度固定为 80px
- 滑动距离小于 40px 时会自动回弹
- 点击操作按钮后会自动关闭
- 最多建议 2 个操作按钮
