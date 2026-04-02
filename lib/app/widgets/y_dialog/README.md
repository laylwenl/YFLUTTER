# CommonDialog

通用对话框组件，提供确认、信息提示等常用弹窗能力。

## 文件

| 文件 | 说明 |
|------|------|
| `common_confirm_dialog.dart` | 带"确认 / 取消"按钮的确认对话框 |
| `index.dart` | 统一导出入口 |

## 使用示例

```dart
// 确认对话框
Get.dialog(
  CommonConfirmDialog(
    title: '删除确认',
    content: '确定要删除这条记录吗？此操作不可撤销。',
    confirmText: '删除',
    cancelText: '取消',
    onConfirm: () {
      controller.deleteItem();
      Get.back();
    },
  ),
);
```

## 参数说明（CommonConfirmDialog）

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `title` | `String` | - | 对话框标题 |
| `content` | `String` | - | 对话框内容文字 |
| `confirmText` | `String` | `'确认'` | 确认按钮文字 |
| `cancelText` | `String` | `'取消'` | 取消按钮文字 |
| `onConfirm` | `VoidCallback?` | - | 确认按钮回调 |
| `onCancel` | `VoidCallback?` | - | 取消按钮回调（不传则执行 `Get.back()`） |
