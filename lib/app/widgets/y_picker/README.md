# YPicker 选择器

底部弹出的滚轮选择器组件。

## 组件说明

YPicker 是 Y-Design 的选择器组件。由底部弹窗 + CupertinoPicker 构成，提供流畅的滚轮选择体验。

## 静态方法

### YPicker.show - 显示单列选择器

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| options | List\<String\> | - | 是 | 选项列表 |
| onConfirm | ValueChanged\<int\> | - | 是 | 确认选择的回调，返回选中项的索引 |
| title | String? | null | 否 | 选择器标题 |
| initialIndex | int | 0 | 否 | 初始选中项的索引 |

## 代码示例

### 基础用法
```dart
YPicker.show(
  context,
  options: ['选项 1', '选项 2', '选项 3'],
  onConfirm: (index) {
    print('选中了第 $index 项');
  },
)
```

### 带标题
```dart
YPicker.show(
  context,
  title: '请选择城市',
  options: ['北京', '上海', '广州', '深圳'],
  onConfirm: (index) {
    print('选中了：${options[index]}');
  },
)
```

### 设置初始值
```dart
YPicker.show(
  context,
  options: ['小', '中', '大'],
  initialIndex: 1, // 默认选中"中"
  onConfirm: (index) {},
)
```

### 完整示例
```dart
class SizeSelector extends StatefulWidget {
  @override
  State<SizeSelector> createState() => _SizeSelectorState();
}

class _SizeSelectorState extends State<SizeSelector> {
  String selectedSize = '中';
  final List<String> sizes = ['小', '中', '大', '特大'];

  void _showPicker() {
    YPicker.show(
      context,
      title: '选择尺寸',
      options: sizes,
      initialIndex: sizes.indexOf(selectedSize),
      onConfirm: (index) {
        setState(() {
          selectedSize = sizes[index];
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return YCell(
      title: '尺寸',
      note: selectedSize,
      onTap: _showPicker,
    );
  }
}
```

## 使用场景

- 单项选择
- 尺寸选择
- 地区选择
- 分类筛选

## 注意事项

- 选择器以 BottomSheet 形式弹出
- 点击取消或遮罩层会关闭选择器
- 只有点击确定才会触发 onConfirm 回调
- 支持深色模式自动适配

---

# YDatePicker 日期选择器（Picker 版本）

底部弹出的日期选择器。

## 组件说明

此版本的 YDatePicker 与 y_date_picker 目录下的组件功能类似，都提供日期选择功能。建议统一使用 y_date_picker 目录下的版本。

## 静态方法

### YDatePicker.show - 显示日期选择器

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| onConfirm | ValueChanged\<DateTime\> | - | 是 | 确认选择的回调 |
| initialDate | DateTime? | DateTime.now() | 否 | 初始日期 |
| firstDate | DateTime? | null | 否 | 最小可选日期 |
| lastDate | DateTime? | null | 否 | 最大可选日期 |

## 代码示例

```dart
YDatePicker.show(
  context,
  onConfirm: (date) {
    print('选择的日期：$date');
  },
)
```

## 注意事项

- 建议使用 y_date_picker 目录下的 YDatePicker 组件
- 该组件提供更完整的日期时间选择功能
