# YToast & YLoading 轻提示与加载

轻量级的信息反馈与状态加载。

## YToast 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| message | String | - | 提示文本 |
| icon | IconData? | - | 提示图标 |
| duration | Duration | 2s | 显示时长 |

## YLoading 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String? | - | 加载文字 |
| size | double | 24 | 动画尺寸 |
| color | Color | YDesignTokens.primary | 动画颜色 |

## 代码演示

```dart
YToast.show(context, message: '操作成功');

YLoading.show(context, text: '加载中...');
```
---
# YDialog & YActionSheet 对话框与动作面板

强交互式的结构化弹窗。

## YDialog 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | - | 标题内容 |
| content | String? | - | 描述内容 |
| confirmText | String | '确定' | 确定按钮文本 |
| cancelText | String | '取消' | 取消按钮文本 |
| onConfirm | VoidCallback? | - | 确定回调 |
| showCancel | bool | true | 是否显示取消按钮 |

## YActionSheet 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String? | - | 标题提示 |
| actions | List<YActionItem> | - | 动作项列表 |
| cancelText | String | '取消' | 取消项文本 |

## 代码演示

```dart
YDialog.show(context, title: '删除确认', content: '确定要删除这条商品吗？');

YActionSheet.show(context, actions: [
  YActionItem(label: '分享'),
  YActionItem(label: '收藏'),
  YActionItem(label: '删除', isDanger: true),
]);
```
---
# YAlert & YNotification 警告提示与通知

非交互式的信息提醒。

## YAlert 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| message | String | - | 标题内容 |
| description | String? | - | 详细描述 |
| type | YAlertType | YAlertType.info | 提示类型 (info, success, warning, error) |
| showIcon | bool | true | 是否显示图标 |

## YNotification 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| message | String | - | 通知标题 |
| description | String? | - | 通知描述 |
| icon | IconData? | - | 通知图标 |

## 代码演示

```dart
YAlert(message: '该订单已超时', type: YAlertType.warning)

YNotification.show(context, message: '系统通知', description: '您的账户已成功登录')
```
---
# YResult 结果页

操作流程结束后的反馈展示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | - | 结果标题 |
| subTitle | String? | - | 辅助说明 |
| status | YAlertType | YAlertType.success | 结果状态 (success, error, warning, info) |
| icon | Widget? | - | 自定义图标 |
| extra | Widget? | - | 下方操作按钮区 |

## 代码演示

```dart
YResult(
  title: '支付完成',
  subTitle: '您的订单已经排在制作队列中，请稍等',
  status: YAlertType.success,
  extra: YButton(text: '返回首页', onPressed: () {}),
)
```
---
# YFab & YSwipeCell 悬浮按钮与滑动单元格

高级交互操作。

## YFab 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| onPressed | VoidCallback | - | 点击回调 |
| icon | IconData | - | 图标 |
| backgroundColor| Color | Primary | 背景颜色 |

## 代码演示

```dart
YFab(icon: Icons.add, onPressed: () {})
```
