# CommonCalendarPicker 使用文档

## 概述

`CommonCalendarPicker` 是基于 Bruno UI 的 `BrnCalendarView` 封装的通用日历选择器组件，提供了单选、范围选择和周视图三种模式。

## 功能特性

- ✅ 单选日期
- ✅ 范围选择（开始日期 - 结束日期）
- ✅ 周视图选择
- ✅ 月视图选择
- ✅ 自定义标题
- ✅ 最小/最大日期限制
- ✅ 初始日期设置
- ✅ 日期格式化工具

## 使用方法

### 1. 单选日期（月视图）

最常用的场景，选择单个日期。

```dart
import 'package:your_app/app/widgets/common_calendar/common_calendar_picker.dart';

// 显示日历选择器
final selectedDate = await CommonCalendarPicker.showSinglePicker(
  context: context,
  title: '选择生产日期',
  initialDate: DateTime.now(),
  minDate: DateTime(2020, 1, 1),
  maxDate: DateTime(2030, 12, 31),
  onConfirm: (date) {
    print('选中日期: ${CommonCalendarPicker.formatDate(date)}');
  },
);

// 使用返回的日期
if (selectedDate != null) {
  String formattedDate = CommonCalendarPicker.formatDate(selectedDate);
  print('格式化日期: $formattedDate'); // 2024-03-04
}
```

### 2. 范围选择

选择日期范围，如开始日期和结束日期。

```dart
final result = await CommonCalendarPicker.showRangePicker(
  context: context,
  title: '选择日期范围',
  initialStartDate: DateTime(2024, 1, 1),
  initialEndDate: DateTime(2024, 1, 31),
  minDate: DateTime(2020, 1, 1),
  maxDate: DateTime(2030, 12, 31),
  onConfirm: (startDate, endDate) {
    if (startDate != null && endDate != null) {
      print('开始: ${CommonCalendarPicker.formatDate(startDate)}');
      print('结束: ${CommonCalendarPicker.formatDate(endDate)}');
    }
  },
);

// 使用返回的日期范围
if (result != null) {
  DateTime? startDate = result['startDate'];
  DateTime? endDate = result['endDate'];
  
  if (startDate != null && endDate != null) {
    print('范围: $startDate - $endDate');
  }
}
```

### 3. 周视图选择

显示周视图，适合快速选择近期日期。

```dart
final selectedDate = await CommonCalendarPicker.showWeekPicker(
  context: context,
  title: '选择日期',
  initialDate: DateTime.now(),
  minDate: DateTime(2020, 1, 1),
  maxDate: DateTime(2030, 12, 31),
  onConfirm: (date) {
    print('选中日期: ${CommonCalendarPicker.formatDate(date)}');
  },
);
```

## 参数说明

### showSinglePicker 参数

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| context | BuildContext | 是 | - | 上下文 |
| title | String | 否 | '选择日期' | 标题 |
| initialDate | DateTime? | 否 | null | 初始选中日期 |
| minDate | DateTime? | 否 | 当前年份-50年 | 最小日期 |
| maxDate | DateTime? | 否 | 当前年份+50年 | 最大日期 |
| onConfirm | Function(DateTime)? | 否 | null | 确认回调 |

### showRangePicker 参数

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| context | BuildContext | 是 | - | 上下文 |
| title | String | 否 | '选择日期范围' | 标题 |
| initialStartDate | DateTime? | 否 | null | 初始开始日期 |
| initialEndDate | DateTime? | 否 | null | 初始结束日期 |
| minDate | DateTime? | 否 | 当前年份-50年 | 最小日期 |
| maxDate | DateTime? | 否 | 当前年份+50年 | 最大日期 |
| onConfirm | Function(DateTime?, DateTime?)? | 否 | null | 确认回调 |

### showWeekPicker 参数

参数与 `showSinglePicker` 相同。

## 工具方法

### formatDate - 格式化日期

将 DateTime 格式化为 `yyyy-MM-dd` 格式。

```dart
DateTime date = DateTime(2024, 3, 4);
String formatted = CommonCalendarPicker.formatDate(date);
print(formatted); // 2024-03-04
```

### formatDateChinese - 格式化为中文日期

将 DateTime 格式化为 `yyyy年MM月dd日` 格式。

```dart
DateTime date = DateTime(2024, 3, 4);
String formatted = CommonCalendarPicker.formatDateChinese(date);
print(formatted); // 2024年03月04日
```

### parseDate - 解析日期字符串

将日期字符串解析为 DateTime 对象。

```dart
String dateStr = '2024-03-04';
DateTime? date = CommonCalendarPicker.parseDate(dateStr);
print(date); // 2024-03-04 00:00:00.000
```

## 实际应用示例

### 在表单中使用

```dart
// 在控制器中
Future<void> selectDate(BuildContext context, String field) async {
  await CommonCalendarPicker.showSinglePicker(
    context: context,
    title: '选择日期',
    initialDate: CommonCalendarPicker.parseDate(form[field]),
    minDate: DateTime(2020, 1, 1),
    maxDate: DateTime(2030, 12, 31),
    onConfirm: (date) {
      form[field] = CommonCalendarPicker.formatDate(date);
    },
  );
}

// 在视图中
CommonFormItem(
  type: CommonFormItemType.textSelect,
  title: '生产日期',
  hint: '请选择生产日期',
  value: controller.form['createdAt'],
  onTap: () => controller.selectDate(context, 'createdAt'),
)
```

### 选择日期范围

```dart
Future<void> selectDateRange(BuildContext context) async {
  final result = await CommonCalendarPicker.showRangePicker(
    context: context,
    title: '选择统计日期范围',
    initialStartDate: startDate,
    initialEndDate: endDate,
    onConfirm: (start, end) {
      if (start != null && end != null) {
        startDate = start;
        endDate = end;
        // 刷新数据
        fetchData();
      }
    },
  );
}
```

## 样式说明

- 弹窗高度：屏幕高度的 65%（月视图）/ 50%（周视图）
- 圆角：顶部 16px
- 标题栏：带底部分割线
- 取消按钮：灰色 #666666
- 确定按钮：蓝色 #3C9CFF
- 分割线颜色：#F1F6FF

## 注意事项

1. 确保在使用前已安装 Bruno UI 依赖
2. 日历选择器会以底部弹窗形式展示
3. 点击取消或确定按钮会自动关闭弹窗
4. 如果未选择日期就点击确定，`onConfirm` 不会被调用
5. 范围选择时，必须先选择开始日期，再选择结束日期

## 优势

1. **统一接口**：所有日期选择通过统一的 API 调用
2. **易于维护**：日历样式和逻辑集中管理
3. **灵活配置**：支持多种选择模式和自定义参数
4. **开箱即用**：提供常用的日期格式化工具方法
