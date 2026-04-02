# YDivider 分割线

区隔内容的分割线组件。

## 组件说明

YDivider 是 Y-Design 的分割线组件。用于分隔不同的内容区域，支持纯分割线和带文字的分割线两种形式。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| text | String? | null | 否 | 分割线中间的文本 |
| dashed | bool | false | 否 | 是否为虚线（暂未实现） |
| margin | EdgeInsetsGeometry | EdgeInsets.symmetric(vertical: 24) | 否 | 外边距 |
| thickness | double | 1 | 否 | 分割线厚度 |
| color | Color? | null | 否 | 分割线颜色，未指定则使用主题色 |

## 代码示例

### 基础用法
```dart
YDivider()
```

### 带文字
```dart
YDivider(
  text: '分割线文字',
)
```

### 自定义样式
```dart
YDivider(
  thickness: 2,
  color: Colors.grey,
  margin: EdgeInsets.symmetric(vertical: 16),
)
```

### 在列表中使用
```dart
Column(
  children: [
    Text('内容区域 1'),
    YDivider(),
    Text('内容区域 2'),
    YDivider(text: '更多内容'),
    Text('内容区域 3'),
  ],
)
```

### 紧凑间距
```dart
YDivider(
  margin: EdgeInsets.symmetric(vertical: 8),
)
```

## 使用场景

- 内容区域分隔
- 列表项分组
- 表单区域划分
- 页面模块分隔

## 注意事项

- 带文字的分割线会将文字居中显示
- 默认垂直外边距为 24px
- 支持深色模式自动适配
- 虚线样式（dashed）暂未实现
