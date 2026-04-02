# YAlert 警告提示

非交互式的信息提醒。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| message | String | - | 标题内容 |
| description | String? | - | 详细描述 |
| type | YAlertType | YAlertType.info | 提示类型 (info, success, warning, error) |
| showIcon | bool | true | 是否显示图标 |

## 代码演示

```dart
YAlert(message: '该订单已超时', type: YAlertType.warning)
```
