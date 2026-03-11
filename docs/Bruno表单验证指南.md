# Bruno 表单验证和消息提醒使用指南

## 1. 表单字段错误提示

Bruno 的所有表单组件都支持 `error` 参数,用于显示字段级别的错误信息。

### 基本用法

```dart
// 在 Controller 中定义错误状态
final formErrors = <String, String>{}.obs;

// 验证方法
void validateForm() {
  formErrors.clear();
  
  if (form['foodName']?.toString().isEmpty ?? true) {
    formErrors['foodName'] = '请输入食品名称';
  }
  
  if (form['manufacturer']?.toString().isEmpty ?? true) {
    formErrors['manufacturer'] = '请输入生产厂家';
  }
  
  // ... 更多验证
}

// 在视图中使用
Obx(() => CommonFormItem(
  type: CommonFormItemType.text,
  title: '食品名称',
  hint: '请输入食品名称',
  isRequire: true,
  error: controller.formErrors['foodName'] ?? '',
  controller: TextEditingController(text: controller.form['foodName'] ?? ''),
  onChanged: (v) {
    controller.form['foodName'] = v;
    // 清除该字段的错误
    controller.formErrors.remove('foodName');
  },
))
```

### 错误提示样式

Bruno 的表单组件会在字段下方显示红色的错误文本:

```
┌─────────────────────────────┐
│ * 食品名称                   │
│ [输入框]                     │
│ ⚠️ 请输入食品名称            │  ← 红色错误提示
└─────────────────────────────┘
```

## 2. Bruno Toast 消息提醒

Bruno 提供了轻量级的 Toast 提示组件。

### 基本 Toast

```dart
import 'package:bruno/bruno.dart';

// 普通提示
BrnToast.show('操作成功', context);

// 带图标的提示
BrnToast.show(
  '操作成功',
  context,
  duration: BrnDuration.short, // 或 BrnDuration.long
);
```

### 成功/失败/警告 Toast

```dart
// 成功提示
BrnToast.show(
  '保存成功',
  context,
  preIcon: const Icon(Icons.check_circle, color: Colors.green),
);

// 失败提示
BrnToast.show(
  '保存失败',
  context,
  preIcon: const Icon(Icons.error, color: Colors.red),
);

// 警告提示
BrnToast.show(
  '请先选择食品来源',
  context,
  preIcon: const Icon(Icons.warning, color: Colors.orange),
);
```

## 3. GetX Snackbar (当前项目使用)

项目中目前使用 GetX 的 Snackbar:

```dart
// 成功提示
Get.snackbar('成功', '操作成功');

// 错误提示
Get.snackbar('错误', '操作失败');

// 警告提示
Get.snackbar('提示', '请先选择食品来源');

// 自定义样式
Get.snackbar(
  '提示',
  '请输入食品名称',
  backgroundColor: Colors.orange,
  colorText: Colors.white,
  icon: const Icon(Icons.warning, color: Colors.white),
  snackPosition: SnackPosition.BOTTOM,
  duration: const Duration(seconds: 2),
);
```

## 4. Bruno 对话框

### 确认对话框

```dart
BrnDialogManager.showConfirmDialog(
  context,
  title: '确认删除',
  message: '确定要删除这条记录吗？',
  cancel: '取消',
  confirm: '确定',
  onConfirm: () {
    // 确认操作
  },
  onCancel: () {
    // 取消操作
  },
);
```

### 单按钮对话框

```dart
BrnDialogManager.showSingleButtonDialog(
  context,
  label: '知道了',
  message: '操作成功',
  onTap: () {
    Get.back();
  },
);
```

## 5. 完整的表单验证示例

### Controller

```dart
class FoodAddController extends GetxController {
  final form = <String, dynamic>{}.obs;
  final formErrors = <String, String>{}.obs;
  final submitting = false.obs;

  // 验证单个字段
  void validateField(String field) {
    formErrors.remove(field);
    
    switch (field) {
      case 'foodName':
        if (form['foodName']?.toString().isEmpty ?? true) {
          formErrors['foodName'] = '请输入食品名称';
        }
        break;
      case 'manufacturer':
        if (form['manufacturer']?.toString().isEmpty ?? true) {
          formErrors['manufacturer'] = '请输入生产厂家';
        }
        break;
      // ... 更多字段
    }
  }

  // 验证整个表单
  bool validateForm() {
    formErrors.clear();
    
    if (form['foodName']?.toString().isEmpty ?? true) {
      formErrors['foodName'] = '请输入食品名称';
    }
    
    if (form['manufacturer']?.toString().isEmpty ?? true) {
      formErrors['manufacturer'] = '请输入生产厂家';
    }
    
    if (form['category'] == null) {
      formErrors['category'] = '请选择类别';
    }
    
    return formErrors.isEmpty;
  }

  // 提交表单
  Future<void> handleSubmit() async {
    if (!validateForm()) {
      // 显示第一个错误
      final firstError = formErrors.values.first;
      Get.snackbar('提示', firstError);
      return;
    }

    try {
      submitting.value = true;
      // 提交逻辑
      await Future.delayed(const Duration(milliseconds: 500));
      Get.snackbar('成功', '保存成功');
      Get.back();
    } catch (e) {
      Get.snackbar('错误', '保存失败: $e');
    } finally {
      submitting.value = false;
    }
  }
}
```

### View

```dart
Column(
  children: [
    // 食品名称
    Obx(() => CommonFormItem(
      type: CommonFormItemType.text,
      title: '食品名称',
      hint: '请输入食品名称',
      isRequire: true,
      error: controller.formErrors['foodName'] ?? '',
      controller: TextEditingController(text: controller.form['foodName'] ?? '')
        ..selection = TextSelection.fromPosition(
          TextPosition(offset: (controller.form['foodName'] ?? '').length),
        ),
      onChanged: (v) {
        controller.form['foodName'] = v;
        controller.validateField('foodName');
      },
    )),
    
    // 生产厂家
    Obx(() => CommonFormItem(
      type: CommonFormItemType.text,
      title: '生产厂家',
      hint: '请输入生产厂家',
      isRequire: true,
      error: controller.formErrors['manufacturer'] ?? '',
      controller: TextEditingController(text: controller.form['manufacturer'] ?? '')
        ..selection = TextSelection.fromPosition(
          TextPosition(offset: (controller.form['manufacturer'] ?? '').length),
        ),
      onChanged: (v) {
        controller.form['manufacturer'] = v;
        controller.validateField('manufacturer');
      },
    )),
    
    // 类别
    Obx(() => CommonFormItem(
      type: CommonFormItemType.textSelect,
      title: '类别',
      hint: '请选择类别',
      isRequire: true,
      error: controller.formErrors['category'] ?? '',
      value: controller.categoryOptions.firstWhereOrNull(
        (opt) => opt['value'].toString() == controller.form['category']?.toString(),
      )?['label'],
      onTap: () {
        controller.selectCategory(context);
        controller.validateField('category');
      },
    )),
  ],
)
```

## 6. 推荐的使用场景

### 使用表单字段错误提示 (error 参数)
- 实时验证(用户输入时)
- 提交时显示所有错误字段
- 需要用户逐个修正错误的场景

### 使用 Toast/Snackbar
- 操作成功/失败的反馈
- 简单的提示信息
- 不需要用户交互的通知

### 使用对话框
- 需要用户确认的操作(删除、退出等)
- 重要的警告信息
- 需要用户做出选择的场景

## 7. 最佳实践

1. **即时验证**: 在用户输入时清除错误,提交时显示所有错误
2. **友好提示**: 错误信息要清晰、具体,告诉用户如何修正
3. **视觉反馈**: 结合红色文本、图标等视觉元素
4. **避免过度**: 不要在每次输入时都显示错误,等用户完成输入或失去焦点时再验证
5. **统一风格**: 在整个应用中保持一致的错误提示风格

## 8. 迁移建议

如果想从 GetX Snackbar 迁移到 Bruno Toast:

```dart
// 之前
Get.snackbar('提示', '请输入食品名称');

// 之后
BrnToast.show('请输入食品名称', context);

// 或者创建一个工具类统一管理
class ToastUtil {
  static void showSuccess(String message) {
    BrnToast.show(
      message,
      Get.context!,
      preIcon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }
  
  static void showError(String message) {
    BrnToast.show(
      message,
      Get.context!,
      preIcon: const Icon(Icons.error, color: Colors.red),
    );
  }
  
  static void showWarning(String message) {
    BrnToast.show(
      message,
      Get.context!,
      preIcon: const Icon(Icons.warning, color: Colors.orange),
    );
  }
}
```
