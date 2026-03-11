# 通用表单组件

## CommonFormItem

标准的表单项组件，支持多种类型的输入。

### 使用示例

```dart
CommonFormItem(
  type: CommonFormItemType.text,
  title: '供应商名称',
  hint: '请输入供应商名称',
  isRequire: true,
  error: controller.formErrors['name'] ?? '',
  controller: controller.nameController,
  onChanged: (v) => controller.form['name'] = v,
)
```

## CommonFormItemWithSuffix

带后缀图标的表单项组件，样式与 CommonFormItem 保持一致。

### 特点

- 与 CommonFormItem 样式完全一致
- 支持在输入框右侧添加自定义图标
- 支持图标点击事件
- 常用于拍照识别、扫码等场景

### 使用示例

```dart
CommonFormItemWithSuffix(
  title: '供应商名称',
  hint: '请输入供应商名称',
  isRequire: true,
  error: controller.formErrors['name'] ?? '',
  controller: controller.nameController,
  onChanged: (v) => controller.form['name'] = v,
  suffixIcon: const Icon(
    Icons.camera_alt,
    size: 20,
    color: Color(0xFF999999),
  ),
  onSuffixTap: () {
    // 处理图标点击事件
    controller.handleCameraClick();
  },
)
```

### 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| title | String | 是 | 表单项标题 |
| isRequire | bool | 否 | 是否必填，默认 false |
| error | String | 否 | 错误提示文本 |
| hint | String | 否 | 输入提示文本 |
| controller | TextEditingController | 否 | 文本控制器 |
| onChanged | ValueChanged<String> | 否 | 输入变化回调 |
| suffixIcon | Widget | 否 | 后缀图标 |
| onSuffixTap | VoidCallback | 否 | 后缀图标点击回调 |
| backgroundColor | Color | 否 | 背景色 |

### 常见使用场景

1. **拍照识别**：在输入框后添加相机图标，点击后调用拍照识别功能
2. **扫码输入**：在输入框后添加扫码图标，点击后调用扫码功能
3. **语音输入**：在输入框后添加麦克风图标，点击后调用语音输入
4. **快捷操作**：任何需要在输入框旁边添加快捷操作按钮的场景

## 样式规范

两个组件的样式保持完全一致：

- 标题字体：14px，颜色 #262626
- 输入框字体：14px，颜色 #262626
- 提示文字：14px，颜色 #999999
- 必填标记：红色 #FF4D4F
- 错误提示：12px，颜色 #FA3F3F
- 分割线：颜色 #F1F6FF
- 内边距：水平 16px（spacingLarge），垂直 12px（spacingMedium）
