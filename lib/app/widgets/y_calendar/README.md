# YCalendarPicker 日历选择器

## 功能说明

`YCalendarPicker` 是基于 Flutter 原生 Material Design 封装的通用日历选择组件，提供了单选和范围选择两种核心模式，并内置了常用的日期格式化工具。

## 功能特性

- ✅ **单选日期**：支持选择单个日期点。
- ✅ **范围选择**：支持选择开始日期与结束日期的区间。
- ✅ **多语言支持**：完美适配应用国际化配置。
- ✅ **自定义限制**：支持设置可选日期的最小 (minDate) 和最大 (maxDate) 范围。
- ✅ **日期处理工具**：内置 yyyy-MM-dd 及中文格式的解析与格式化方法。

## 使用方法

### 1. 单选日期

```dart
import 'package:y_flutter/app/widgets/y_calendar/y_calendar_picker.dart';

final selectedDate = await YCalendarPicker.showSingleCalendar(
  context: context,
  title: '选择日期',
  initialDate: DateTime.now(),
  onConfirm: (date) {
    print('选中: ${YCalendarPicker.formatDate(date)}');
  },
);
```

### 2. 范围选择

```dart
final result = await YCalendarPicker.showRangeCalendar(
  context: context,
  title: '选择日期范围',
  onConfirm: (start, end) {
    if (start != null && end != null) {
      print('范围: ${YCalendarPicker.formatDate(start)} 至 ${YCalendarPicker.formatDate(end)}');
    }
  },
);

if (result != null) {
  final startDate = result['startDate'];
  final endDate = result['endDate'];
}
```

## 参数说明

### showSingleCalendar 参数

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| context | BuildContext | 是 | - | 上下文 |
| title | String | 否 | '选择日期' | 弹窗标题 |
| initialDate | DateTime? | 否 | null | 初始选中日期 |
| minDate | DateTime? | 否 | 当前-50年 | 可选最小日期 |
| maxDate | DateTime? | 否 | 当前+50年 | 可选最大日期 |
| onConfirm | Function(DateTime)? | 否 | null | 确认选择回调 |

## 工具方法

- `YCalendarPicker.formatDate(date)`: 返回 `yyyy-MM-dd` 格式字符串。
- `YCalendarPicker.formatDateChinese(date)`: 返回 `yyyy年MM月dd日` 格式字符串。
- `YCalendarPicker.parseDate(dateStr)`: 将字符串解析为 `DateTime` 对象。

## 优势

1. **原生体验**：基于 Material Design，性能卓越且符合用户直觉。
2. **轻量化**：不依赖 Bruno 或其他重型第三方 UI 库，保证框架纯净。
3. **品牌化**：配色方案自动跟随 `YThemeExtension` 全局配置。
