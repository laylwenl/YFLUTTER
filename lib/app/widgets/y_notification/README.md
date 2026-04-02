# YNotification 通知

全局通知消息组件。

## 组件说明

YNotification 是 Y-Design 的通知组件。用于展示较长的全局通知消息，从页面顶部弹出，支持图标和描述文本。

## 静态方法

### YNotification.show - 显示通知

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| message | String | - | 是 | 通知标题 |
| description | String? | null | 否 | 通知描述 |
| icon | IconData? | null | 否 | 通知图标 |
| duration | Duration | Duration(seconds: 4) | 否 | 显示时长 |

## 代码示例

### 基础用法
```dart
YNotification.show(
  context,
  message: '系统通知',
)
```

### 带描述
```dart
YNotification.show(
  context,
  message: '新消息',
  description: '您有一条新的订单消息，请及时查看',
)
```

### 带图标
```dart
YNotification.show(
  context,
  message: '更新提示',
  description: '发现新版本，建议立即更新',
  icon: Icons.system_update,
)
```

### 自定义显示时长
```dart
YNotification.show(
  context,
  message: '重要通知',
  description: '这条通知会显示 10 秒',
  duration: Duration(seconds: 10),
)
```

## 使用场景

- 系统通知
- 消息提醒
- 更新提示
- 重要信息告知

## 注意事项

- 通知从页面顶部弹出
- 默认 4 秒后自动消失
- 不会阻止用户操作
- 点击关闭按钮可手动关闭
- 支持深色模式自动适配
