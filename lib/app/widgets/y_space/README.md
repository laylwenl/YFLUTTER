# YSpace 间距

布局间距组件。

## 组件说明

YSpace 是 Y-Design 的间距组件。用于设置组件之间的间距，支持横向和纵向布局，以及自动换行。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| children | List\<Widget\> | - | 是 | 子组件列表 |
| direction | Axis | Axis.horizontal | 否 | 排列方向：horizontal(横向)、vertical(纵向) |
| size | double | YDesignTokens.spacingS | 否 | 间距大小 |
| alignment | MainAxisAlignment? | null | 否 | 对齐方式 |
| wrap | bool | false | 否 | 是否自动换行（仅横向有效） |

## 代码示例

### 横向间距
```dart
YSpace(
  children: [
    YButton(text: '按钮1', onPressed: () {}),
    YButton(text: '按钮2', onPressed: () {}),
    YButton(text: '按钮3', onPressed: () {}),
  ],
)
```

### 纵向间距
```dart
YSpace(
  direction: Axis.vertical,
  children: [
    Text('项目 1'),
    Text('项目 2'),
    Text('项目 3'),
  ],
)
```

### 自定义间距大小
```dart
YSpace(
  size: 24,
  children: [
    Icon(Icons.home),
    Icon(Icons.search),
    Icon(Icons.person),
  ],
)
```

### 自动换行
```dart
YSpace(
  wrap: true,
  size: 8,
  children: [
    YTag('标签1'),
    YTag('标签2'),
    YTag('标签3'),
    YTag('标签4'),
    YTag('标签5'),
  ],
)
```

### 对齐方式
```dart
YSpace(
  alignment: MainAxisAlignment.center,
  children: [
    Text('居中'),
    Text('对齐'),
  ],
)
```

## 使用场景

- 按钮组间距
- 标签列表间距
- 表单项间距
- 任何需要统一间距的布局

## 注意事项

- 横向布局时子组件水平排列
- 纵向布局时子组件垂直排列
- wrap 模式仅对横向布局有效
- 子组件为空时不显示任何内容
