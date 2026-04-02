# YToast 轻提示

轻量级的消息提示组件。

## 组件说明

YToast 是 Y-Design 的轻提示组件。用于轻层级的反馈，在页面中央短暂显示后自动消失，不打断用户操作。

## 静态方法

### YToast.show - 显示提示

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| message | String | - | 是 | 提示消息 |
| icon | IconData? | null | 否 | 提示图标 |
| duration | Duration | Duration(seconds: 2) | 否 | 显示时长 |

### YToast.success - 成功提示

快捷方法，显示带对勾图标的成功提示。

**参数：**
- context: BuildContext
- message: String

### YToast.error - 错误提示

快捷方法，显示带错误图标的错误提示。

**参数：**
- context: BuildContext
- message: String

## 代码示例

### 基础用法
```dart
YToast.show(
  context,
  message: '操作成功',
)
```

### 成功提示
```dart
YToast.success(context, '保存成功');
```

### 错误提示
```dart
YToast.error(context, '网络连接失败');
```

### 自定义图标
```dart
YToast.show(
  context,
  message: '已添加到收藏',
  icon: Icons.favorite,
)
```

### 自定义显示时长
```dart
YToast.show(
  context,
  message: '这条消息会显示 5 秒',
  duration: Duration(seconds: 5),
)
```

### 表单提交示例
```dart
Future<void> submitForm() async {
  try {
    await api.submit(data);
    YToast.success(context, '提交成功');
    Navigator.pop(context);
  } catch (e) {
    YToast.error(context, '提交失败，请重试');
  }
}
```

## 使用场景

- 操作成功反馈
- 错误提示
- 简单信息提醒
- 非阻塞式通知

## 注意事项

- 提示会在屏幕中央显示
- 默认 2 秒后自动消失
- 不会阻止用户操作
- 多次调用会叠加显示
- 支持深色模式自动适配

---

# YLoading 加载

加载状态展示组件。

## 组件说明

YLoading 是 Y-Design 的加载组件。提供圆形加载指示器，支持文字说明和全屏加载模式。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| text | String? | null | 否 | 加载文字 |
| size | double | 24.0 | 否 | 加载指示器大小 |
| color | Color | YDesignTokens.primary | 否 | 加载指示器颜色 |

## 静态方法

### YLoading.show - 全屏加载

显示全屏加载对话框。

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| text | String | '加载中...' | 否 | 加载文字 |

## 代码示例

### 基础用法
```dart
YLoading(
  text: '加载中...',
)
```

### 全屏加载
```dart
// 显示加载
YLoading.show(context, text: '提交中...');

// 执行异步操作
await Future.delayed(Duration(seconds: 2));

// 关闭加载
Navigator.pop(context);
```

### 自定义样式
```dart
YLoading(
  text: '处理中',
  size: 32.0,
  color: Colors.blue,
)
```

## 使用场景

- 页面数据加载
- 表单提交等待
- 异步操作进行中
- 全屏加载遮罩

## 注意事项

- YLoading.show 会显示模态对话框，阻止用户操作
- 需要手动调用 Navigator.pop 关闭
- 全屏加载适合耗时较短的操作
- 支持深色模式自动适配
