# YSpace 间距

控制组件间距的容器。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| children | List<Widget> | - | 子组件列表 |
| direction | Axis | Axis.horizontal | 间距方向 |
| size | double | 12 | 间距大小 |
| align | WrapAlignment | WrapAlignment.start | 对齐方式 |

## 代码演示

```dart
YSpace(
  size: 16,
  children: [
    YButton(text: '按钮1'),
    YButton(text: '按钮2'),
  ],
)
```
