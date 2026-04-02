# YDatePicker 日期选择器

日期和时间选择组件。

## 组件说明

YDatePicker 是 Y-Design 的日期选择器组件，基于 CupertinoDatePicker 配合 BottomSheet 实现。提供日期选择、日期时间选择和时间选择三种模式，支持设置最小/最大日期范围。

## 静态方法

### showDatePicker - 显示日期选择器

选择年月日。

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| onConfirm | Function(DateTime) | - | 是 | 确认选择的回调 |
| initialDate | DateTime? | DateTime.now() | 否 | 初始日期 |
| minDate | DateTime? | DateTime(1970, 1, 1) | 否 | 最小可选日期 |
| maxDate | DateTime? | DateTime(2100, 12, 31) | 否 | 最大可选日期 |

### showDateTimePicker - 显示日期时间选择器

选择年月日时分。

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| onConfirm | Function(DateTime) | - | 是 | 确认选择的回调 |
| initialDateTime | DateTime? | DateTime.now() | 否 | 初始日期时间 |
| minDateTime | DateTime? | DateTime(1970, 1, 1) | 否 | 最小可选日期时间 |
| maxDateTime | DateTime? | DateTime(2100, 12, 31) | 否 | 最大可选日期时间 |

### showTimePicker - 显示时间选择器

选择时分秒。

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| onConfirm | Function(DateTime) | - | 是 | 确认选择的回调 |
| initialTime | DateTime? | DateTime.now() | 否 | 初始时间 |

## 工具方法

| 方法 | 返回类型 | 说明 |
| :--- | :--- | :--- |
| formatDate(DateTime) | String | 格式化日期为 yyyy-MM-dd |
| formatDateChinese(DateTime) | String | 格式化日期为 yyyy年MM月dd日 |
| formatDateTime(DateTime) | String | 格式化日期时间为 yyyy-MM-dd HH:mm:ss |
| formatDateTimeShort(DateTime) | String | 格式化日期时间为 yyyy-MM-dd HH:mm |
| formatTime(DateTime) | String | 格式化时间为 HH:mm:ss |
| formatTimeShort(DateTime) | String | 格式化时间为 HH:mm |
| parseDate(String?) | DateTime? | 解析日期字符串 |

## 代码示例

### 选择日期
```dart
YDatePicker.showDatePicker(
  context: context,
  onConfirm: (date) {
    print('选择的日期：${YDatePicker.formatDate(date)}');
  },
)
```

### 选择日期时间
```dart
YDatePicker.showDateTimePicker(
  context: context,
  onConfirm: (dateTime) {
    print('选择的日期时间：${YDatePicker.formatDateTime(dateTime)}');
  },
)
```

### 选择时间
```dart
YDatePicker.showTimePicker(
  context: context,
  onConfirm: (time) {
    print('选择的时间：${YDatePicker.formatTime(time)}');
  },
)
```

### 设置日期范围
```dart
YDatePicker.showDatePicker(
  context: context,
  initialDate: DateTime.now(),
  minDate: DateTime(2020, 1, 1),
  maxDate: DateTime(2025, 12, 31),
  onConfirm: (date) {
    print(YDatePicker.formatDateChinese(date));
  },
)
```

### 格式化日期
```dart
final now = DateTime.now();

// yyyy-MM-dd
print(YDatePicker.formatDate(now)); // 2024-01-15

// yyyy年MM月dd日
print(YDatePicker.formatDateChinese(now)); // 2024年01月15日

// yyyy-MM-dd HH:mm:ss
print(YDatePicker.formatDateTime(now)); // 2024-01-15 14:30:00

// HH:mm
print(YDatePicker.formatTimeShort(now)); // 14:30
```

## 使用场景

- 生日选择
- 预约时间选择
- 日程安排
- 时间范围筛选

## 注意事项

- 选择器以 BottomSheet 形式弹出
- 使用 24 小时制
- 时间选择器返回的 DateTime 日期部分为当天
- 所有格式化方法都是静态方法，可直接调用
