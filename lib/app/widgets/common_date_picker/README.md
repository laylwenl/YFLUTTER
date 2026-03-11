# 通用日期选择器组件

## 组件说明

基于 Bruno 的 `BrnMultiDataPicker` 自定义实现的中文滚轮日期选择器。

由于 Bruno 的 `BrnDatePicker` 存在月份不显示的 bug，因此使用 Bruno 的基础多列选择器 `BrnMultiDataPicker` 自定义实现，完美显示年月日三列。

## 文件结构

- `common_date_picker.dart` - 通用日期选择器（Bruno 自定义实现）

## 使用方法

### 基本用法

```dart
import 'package:cloud_coding_archiving/app/widgets/common_date_picker/common_date_picker.dart';

// 选择日期（年月日）
CommonDatePicker.showDatePicker(
  context: context,
  initialDate: DateTime.now(),
  minDate: DateTime(2020),
  maxDate: DateTime(2030),
  onConfirm: (selectedDate) {
    print('选中日期: ${CommonDatePicker.formatDate(selectedDate)}');
  },
);

// 选择日期时间（年月日 时分）
CommonDatePicker.showDateTimePicker(
  context: context,
  initialDateTime: DateTime.now(),
  onConfirm: (selectedDateTime) {
    print('选中: ${CommonDatePicker.formatDateTime(selectedDateTime)}');
  },
);

// 选择时间（时分秒）
CommonDatePicker.showTimePicker(
  context: context,
  initialTime: DateTime.now(),
  onConfirm: (selectedTime) {
    print('选中时间: ${CommonDatePicker.formatTime(selectedTime)}');
  },
);
```

### 格式化工具

```dart
// 格式化为 yyyy-MM-dd
String dateStr = CommonDatePicker.formatDate(DateTime.now()); 
// 输出: 2024-03-15

// 格式化为中文格式 yyyy年MM月dd日
String dateStrCn = CommonDatePicker.formatDateChinese(DateTime.now()); 
// 输出: 2024年03月15日

// 格式化日期时间 yyyy-MM-dd HH:mm:ss
String dateTimeStr = CommonDatePicker.formatDateTime(DateTime.now());
// 输出: 2024-03-15 14:30:00

// 格式化日期时间 yyyy-MM-dd HH:mm
String dateTimeShortStr = CommonDatePicker.formatDateTimeShort(DateTime.now());
// 输出: 2024-03-15 14:30

// 格式化时间 HH:mm:ss
String timeStr = CommonDatePicker.formatTime(DateTime.now());
// 输出: 14:30:00

// 格式化时间 HH:mm
String timeShortStr = CommonDatePicker.formatTimeShort(DateTime.now());
// 输出: 14:30

// 解析日期字符串
DateTime? date = CommonDatePicker.parseDate('2024-03-15');
```

## 特性

- ✅ 完美的中文支持
- ✅ iOS 风格滚轮选择器
- ✅ 正确显示年月日三列
- ✅ 支持日期、日期时间、时间选择
- ✅ 基于 Bruno UI 组件库，无需额外依赖
- ✅ 底部弹窗展示
- ✅ 提供多种日期格式化方法
- ✅ 用户体验好
- ✅ 支持年月联动（选择年份或月份时，日期列会自动更新）

## 依赖配置

只需要 Bruno UI 组件库：

```yaml
dependencies:
  bruno: ^3.4.3
```

## 在 Controller 中使用示例

```dart
import 'package:cloud_coding_archiving/app/widgets/common_date_picker/common_date_picker.dart';

class FoodAddController extends GetxController {
  final form = <String, dynamic>{
    'createdAt': null,
    'expiresAt': null,
  }.obs;

  late DateTime minDate;
  late DateTime maxDate;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    minDate = DateTime(now.year - 50, 1, 1);
    maxDate = DateTime(now.year + 50, 12, 31);
  }

  // 使用通用日期选择器
  Future<void> selectDate(BuildContext context, String field) async {
    CommonDatePicker.showDatePicker(
      context: context,
      initialDate: CommonDatePicker.parseDate(form[field]) ?? DateTime.now(),
      minDate: minDate,
      maxDate: maxDate,
      onConfirm: (selectedDate) {
        form[field] = CommonDatePicker.formatDate(selectedDate);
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
  title: '生产日期',
  hint: '请选择生产日期',
  isRequire: true,
  value: controller.form['createdAt'],
  onTap: () => controller.selectDate(context, 'createdAt'),
),
```

## 实现原理

由于 Bruno 的 `BrnDatePicker` 存在月份不显示的 bug，本组件使用 Bruno 的基础多列选择器 `BrnMultiDataPicker` 自定义实现：

1. 创建自定义的数据适配器 `BrnMultiDataPickerDelegate`
2. 实现年、月、日三列数据源
3. 支持年月联动（选择年份或月份时，日期列会自动更新天数）
4. 处理闰年和不同月份的天数差异

## 技术优势

- 使用 Bruno 的基础组件，保持技术栈统一
- 无需引入第三方日期选择器依赖
- 完全可控的实现，可以根据需求自定义
- 正确显示年月日三列，解决了 Bruno 原生组件的 bug

## 注意事项

1. 组件基于 Bruno UI 的 `BrnMultiDataPicker`
2. 完全中文化，无需额外配置
3. 滚轮选择器样式，用户体验好
4. 正确显示年、月、日三列
5. 支持年月联动，自动处理闰年和月份天数
6. 回调函数使用 `onConfirm` 参数
