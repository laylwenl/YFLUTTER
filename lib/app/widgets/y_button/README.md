# YButton 按钮

常用的操作按钮。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String | - | 按钮文字 |
| onPressed | VoidCallback? | - | 点击回调 |
| type | YButtonType | YButtonType.primary | 按钮类型 (primary, secondary, outline, text) |
| size | YButtonSize | YButtonSize.medium | 按钮尺寸 (small, medium, large) |
| isDisabled | bool | false | 是否禁用 |
| isLoading | bool | false | 是否加载中 |
| icon | IconData? | - | 前置图标 |

## 代码演示

```dart
YButton(
  text: '主要按钮',
  onPressed: () => print('点击了按钮'),
)

YButton(
  text: '禁用按钮',
  isDisabled: true,
  onPressed: () {},
)
```
