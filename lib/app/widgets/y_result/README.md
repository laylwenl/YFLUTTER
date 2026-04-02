# YResult 结果页

操作结果展示组件。

## 组件说明

YResult 是 Y-Design 的结果页组件。用于展示操作结果，如成功、失败、警告等状态。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| title | String | - | 是 | 结果标题 |
| subTitle | String? | null | 否 | 结果副标题 |
| icon | Widget? | null | 否 | 自定义图标 |
| extra | Widget? | null | 否 | 额外操作区域 |
| status | YAlertType | YAlertType.success | 否 | 结果状态 |

## 枚举类型

### YAlertType
- `success` - 成功状态（绿色）
- `error` - 错误状态（红色）
- `warning` - 警告状态（橙色）
- `info` - 信息状态（蓝色）

## 代码示例

### 成功结果
```dart
YResult(
  status: YAlertType.success,
  title: '提交成功',
  subTitle: '您的订单已提交，我们会尽快处理',
  extra: YButton(
    text: '返回首页',
    onPressed: () {
      Navigator.pop(context);
    },
  ),
)
```

### 失败结果
```dart
YResult(
  status: YAlertType.error,
  title: '提交失败',
  subTitle: '网络连接失败，请检查网络后重试',
  extra: YButton(
    text: '重新提交',
    onPressed: () {
      // 重试逻辑
    },
  ),
)
```

### 自定义图标
```dart
YResult(
  status: YAlertType.warning,
  title: '等待审核',
  subTitle: '您的申请正在审核中，请耐心等待',
  icon: Icon(Icons.hourglass_empty, size: 72, color: YDesignTokens.warning),
)
```

## 使用场景

- 表单提交结果
- 支付结果
- 操作反馈
- 审核状态

## 注意事项

- 通常作为独立页面使用
- 支持自定义图标和操作按钮
- 自动根据状态显示对应颜色的图标
