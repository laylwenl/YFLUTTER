# YLink 链接

可点击的链接文本组件。

## 组件说明

YLink 是 Y-Design 的链接组件。用于展示可点击的链接文本，支持下划线样式。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| text | String | - | 是 | 链接文字 |
| onTap | VoidCallback? | null | 否 | 点击回调 |
| fontSize | double? | null | 否 | 字体大小 |
| color | Color? | null | 否 | 文字颜色，未指定则使用主题色 |
| underline | bool | false | 否 | 是否显示下划线 |

## 代码示例

### 基础用法
```dart
YLink(
  '查看详情',
  onTap: () {
    Navigator.push(...);
  },
)
```

### 带下划线
```dart
YLink(
  '用户协议',
  underline: true,
  onTap: () {},
)
```

### 自定义颜色
```dart
YLink(
  '联系我们',
  color: Colors.blue,
  onTap: () {},
)
```

### 在文本中使用
```dart
Row(
  children: [
    Text('已阅读并同意'),
    YLink(
      '《用户协议》',
      underline: true,
      onTap: () {},
    ),
  ],
)
```

## 使用场景

- 页面跳转链接
- 协议链接
- 外部链接
- 操作入口

## 注意事项

- 默认使用主题色
- 点击时无视觉反馈，建议配合下划线使用
- 适合在文本流中使用
