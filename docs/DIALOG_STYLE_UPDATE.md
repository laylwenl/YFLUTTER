# 弹窗样式统一更新

## 📝 更新说明

已将返回按钮的确认弹窗从 `AlertDialog` 统一改为 `BrnDialogManager`，与交卷弹窗保持一致的样式。

---

## 🔄 修改内容

### 修改文件
`lib/app/modules/business/exam/common/exam_lifecycle_mixin.dart`

### 修改方法
`handleBackPress()`

### 修改前
```dart
// 使用 Get.dialog 和 AlertDialog
final result = await Get.dialog<bool>(
  AlertDialog(
    title: const Text('温馨提示'),
    content: Text(content),
    actions: [
      TextButton(
        onPressed: () => Get.back(result: false),
        child: const Text('继续答题'),
      ),
      TextButton(
        onPressed: () => Get.back(result: true),
        child: const Text('确认返回'),
      ),
    ],
  ),
);
```

### 修改后
```dart
// 使用 BrnDialogManager，与交卷弹窗保持一致
final dialogContext = Get.context!;
bool result = false;

BrnDialogManager.showConfirmDialog(
  dialogContext,
  title: '温馨提示',
  message: content,
  cancel: '继续答题',
  confirm: '确认返回',
  onConfirm: () {
    Navigator.of(dialogContext, rootNavigator: true).pop();
    result = true;
  },
  onCancel: () {
    Navigator.of(dialogContext, rootNavigator: true).pop();
    result = false;
  },
);

// 等待弹窗关闭
await Future.delayed(const Duration(milliseconds: 500));

if (result) {
  await submitPaper();
  return true;
}
return false;
```

---

## 🎨 样式对比

### 修改前
- 使用 Material Design 的 AlertDialog
- 样式与交卷弹窗不一致
- 按钮样式不同

### 修改后
- 使用 Bruno 的 BrnDialogManager
- 样式与交卷弹窗一致
- 按钮样式统一
- 用户体验更好

---

## 📊 弹窗统一情况

| 弹窗 | 位置 | 样式 | 状态 |
|------|------|------|------|
| 交卷确认 | `exam_paper_controller.dart` | BrnDialogManager | ✅ |
| 返回确认 | `exam_lifecycle_mixin.dart` | BrnDialogManager | ✅ |
| 提交确认 | `exam_paper_controller.dart` | BrnDialogManager | ✅ |

---

## ✅ 验证

### 测试场景
- [ ] 进入答题页
- [ ] 点击返回按钮
- [ ] 验证弹窗样式与交卷弹窗一致
- [ ] 验证按钮功能正常
- [ ] 点击"继续答题"返回答题页
- [ ] 再次点击返回按钮
- [ ] 点击"确认返回"自动交卷

### 预期结果
✅ 弹窗样式统一，用户体验一致

---

## 📝 相关代码

### 交卷弹窗（参考）
```dart
// exam_paper_controller.dart
BrnDialogManager.showConfirmDialog(
  dialogContext,
  title: '确认提交考试',
  message: content,
  cancel: '继续作答',
  confirm: '确认提交',
  onConfirm: () {
    Navigator.of(dialogContext, rootNavigator: true).pop();
    submitPaper();
  },
  onCancel: () {
    Navigator.of(dialogContext, rootNavigator: true).pop();
  },
);
```

### 返回弹窗（已更新）
```dart
// exam_lifecycle_mixin.dart
BrnDialogManager.showConfirmDialog(
  dialogContext,
  title: '温馨提示',
  message: content,
  cancel: '继续答题',
  confirm: '确认返回',
  onConfirm: () {
    Navigator.of(dialogContext, rootNavigator: true).pop();
    result = true;
  },
  onCancel: () {
    Navigator.of(dialogContext, rootNavigator: true).pop();
    result = false;
  },
);
```

---

## 🎯 优势

1. **样式统一** - 所有弹窗使用同一组件
2. **用户体验** - 视觉风格一致
3. **易于维护** - 统一的弹窗管理
4. **品牌一致** - 使用 Bruno 设计系统

---

## 📚 相关文档

- `EXAM_FLOW_COMPARISON.md` - 流程对比
- `EXAM_QUICK_REFERENCE.md` - 快速参考
- `EXAM_IMPLEMENTATION_GUIDE.md` - 实现指南

---

**更新日期**: 2024-03-10
**更新内容**: 弹窗样式统一
**状态**: ✅ 完成
