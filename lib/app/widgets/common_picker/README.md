# 通用选择器组件

## 组件说明

基于 Bruno 的 `BrnMultiDataPicker` 实现的通用单选选择器。

## 文件结构

- `common_single_picker.dart` - 通用单选选择器

## 使用方法

### 基本用法

```dart
import 'package:cloud_coding_archiving/app/widgets/common_picker/common_single_picker.dart';

// 显示单选选择器
CommonSinglePicker.show(
  context: context,
  title: '选择类别',
  options: [
    {'label': '肉制品', 'value': '1'},
    {'label': '蔬菜', 'value': '2'},
    {'label': '水果', 'value': '3'},
  ],
  selectedValue: '1', // 当前选中的值
  onConfirm: (value) {
    print('选中的值: $value');
  },
);
```

## 特性

- ✅ 完美的中文支持
- ✅ iOS 风格滚轮选择器
- ✅ 基于 Bruno UI 组件库
- ✅ 底部弹窗展示
- ✅ 支持初始选中值
- ✅ 简洁易用的 API

## 在 Controller 中使用示例

```dart
import 'package:cloud_coding_archiving/app/widgets/common_picker/common_single_picker.dart';

class FoodAddController extends GetxController {
  final form = <String, dynamic>{
    'category': null,
    'source': null,
  }.obs;

  final categoryOptions = <Map<String, dynamic>>[
    {'label': '肉制品', 'value': '1'},
    {'label': '蔬菜', 'value': '2'},
    {'label': '水果', 'value': '3'},
  ].obs;

  final sourceOptions = <Map<String, dynamic>>[
    {'label': '自产', 'value': '1'},
    {'label': '供应商', 'value': '2'},
  ].obs;

  // 选择类别
  void selectCategory(BuildContext context) {
    CommonSinglePicker.show(
      context: context,
      title: '选择类别',
      options: categoryOptions,
      selectedValue: form['category'],
      onConfirm: (value) {
        form['category'] = value;
        // 可以在这里添加其他逻辑
      },
    );
  }

  // 选择食品来源
  void selectSource(BuildContext context) {
    CommonSinglePicker.show(
      context: context,
      title: '选择食品来源',
      options: sourceOptions,
      selectedValue: form['source'],
      onConfirm: (value) {
        form['source'] = value;
        // 根据选择的来源执行不同的逻辑
        if (value.toString() == '1') {
          // 自产
        } else {
          // 供应商
        }
      },
    );
  }
}
```

## 在 View 中使用示例

```dart
import 'package:cloud_coding_archiving/app/widgets/common_form/common_form_item.dart';

// 在表单中使用
CommonFormItem(
  type: CommonFormItemType.textSelect,
  title: '类别',
  hint: '请选择类别',
  isRequire: true,
  value: controller.categoryOptions.firstWhereOrNull(
    (opt) => opt['value'].toString() == controller.form['category']?.toString(),
  )?['label'],
  onTap: () => controller.selectCategory(context),
),
```

## 参数说明

### show 方法参数

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| context | BuildContext | 是 | 上下文 |
| title | String | 是 | 选择器标题 |
| options | List<Map<String, dynamic>> | 是 | 选项列表，每个选项包含 label 和 value |
| selectedValue | dynamic | 否 | 当前选中的值 |
| onConfirm | Function(dynamic) | 是 | 确认回调，返回选中的值 |

### options 数据格式

```dart
[
  {
    'label': '显示文本',  // 必填，显示给用户看的文本
    'value': '值',       // 必填，实际的值
  },
  // ...更多选项
]
```

## 实现原理

使用 Bruno 的 `BrnMultiDataPicker` 实现单列选择器：

1. 创建自定义的数据适配器 `_SinglePickerDelegate`
2. 实现单列数据源
3. 根据 selectedValue 自动定位到当前选中项
4. 确认时返回选中项的 value 值

## 技术优势

- 使用 Bruno 的基础组件，保持技术栈统一
- 无需引入第三方选择器依赖
- 完全可控的实现，可以根据需求自定义
- 简洁的 API 设计，易于使用

## 注意事项

1. 组件基于 Bruno UI 的 `BrnMultiDataPicker`
2. options 中的每个选项必须包含 label 和 value 字段
3. selectedValue 会自动匹配 options 中的 value 字段
4. 回调函数 onConfirm 返回的是选中项的 value 值
