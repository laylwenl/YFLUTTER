# YAlert 警告提示

页面级的非交互式信息提醒组件。

## 组件说明

YAlert 是 Y-Design 的警告提示组件。用于在页面中显示重要的提示信息，支持信息、成功、警告、错误四种类型，每种类型都有对应的颜色和图标。适用于需要用户注意但不需要立即操作的场景。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| message | String | - | 是 | 提示标题内容 |
| description | String? | null | 否 | 详细描述文本 |
| type | YAlertType | YAlertType.info | 否 | 提示类型：info(信息)、success(成功)、warning(警告)、error(错误) |
| showIcon | bool | true | 否 | 是否显示左侧图标 |

## 枚举类型

### YAlertType
- `info` - 信息提示，蓝色主题
- `success` - 成功提示，绿色主题
- `warning` - 警告提示，橙色主题
- `error` - 错误提示，红色主题

## 代码示例

### 基础用法
```dart
YAlert(
  message: '这是一条提示信息',
)
```

### 不同类型
```dart
// 信息提示
YAlert(
  message: '这是一条普通信息',
  type: YAlertType.info,
)

// 成功提示
YAlert(
  message: '操作成功',
  type: YAlertType.success,
)

// 警告提示
YAlert(
  message: '该订单已超时',
  type: YAlertType.warning,
)

// 错误提示
YAlert(
  message: '操作失败，请重试',
  type: YAlertType.error,
)
```

### 带描述信息
```dart
YAlert(
  message: '注意事项',
  description: '请仔细阅读以下内容，确保您已了解所有重要信息。',
  type: YAlertType.warning,
)
```

### 不显示图标
```dart
YAlert(
  message: '纯文本提示',
  showIcon: false,
)
```

## 使用场景

- 页面顶部的全局提示
- 表单验证结果展示
- 操作结果反馈
- 重要信息告知

## 注意事项

- YAlert 是静态展示组件，不会自动消失
- 如需自动消失的提示，请使用 YToast 组件
- 描述文本支持多行显示
- 图标会根据类型自动匹配
