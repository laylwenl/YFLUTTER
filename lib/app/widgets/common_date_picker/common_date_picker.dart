import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';

/// 通用日期选择器（中文滚轮）
/// 
/// 基于 Bruno 的 BrnMultiDataPicker 自定义实现
class CommonDatePicker {
  /// 显示日期选择器（年月日）
  static void showDatePicker({
    required BuildContext context,
    DateTime? initialDate,
    DateTime? minDate,
    DateTime? maxDate,
    required Function(DateTime) onConfirm,
  }) {
    final now = DateTime.now();
    final initial = initialDate ?? now;
    final min = minDate ?? DateTime(1970, 1, 1);
    final max = maxDate ?? DateTime(2100, 12, 31);

    final delegate = _DatePickerDelegate(
      initialDate: initial,
      minDate: min,
      maxDate: max,
    );

    final picker = BrnMultiDataPicker(
      context: context,
      title: '选择日期',
      delegate: delegate,
      confirmClick: (selectedIndexList) {
        if (selectedIndexList.length == 3) {
          final year = min.year + (selectedIndexList[0] as int);
          final month = (selectedIndexList[1] as int) + 1;
          final day = (selectedIndexList[2] as int) + 1;
          final selectedDate = DateTime(year, month, day);
          onConfirm(selectedDate);
        }
      },
    );

    picker.show();
  }

  /// 显示日期时间选择器（年月日 时分）
  static void showDateTimePicker({
    required BuildContext context,
    DateTime? initialDateTime,
    DateTime? minDateTime,
    DateTime? maxDateTime,
    required Function(DateTime) onConfirm,
  }) {
    final now = DateTime.now();
    final initial = initialDateTime ?? now;
    final min = minDateTime ?? DateTime(1970, 1, 1);
    final max = maxDateTime ?? DateTime(2100, 12, 31);

    final delegate = _DateTimePickerDelegate(
      initialDateTime: initial,
      minDateTime: min,
      maxDateTime: max,
    );

    final picker = BrnMultiDataPicker(
      context: context,
      title: '选择日期时间',
      delegate: delegate,
      confirmClick: (selectedIndexList) {
        if (selectedIndexList.length == 5) {
          final year = min.year + (selectedIndexList[0] as int);
          final month = (selectedIndexList[1] as int) + 1;
          final day = (selectedIndexList[2] as int) + 1;
          final hour = selectedIndexList[3] as int;
          final minute = selectedIndexList[4] as int;
          final selectedDateTime = DateTime(year, month, day, hour, minute);
          onConfirm(selectedDateTime);
        }
      },
    );

    picker.show();
  }

  /// 显示时间选择器（时分秒）
  static void showTimePicker({
    required BuildContext context,
    DateTime? initialTime,
    required Function(DateTime) onConfirm,
  }) {
    final now = DateTime.now();
    final initial = initialTime ?? now;

    final delegate = _TimePickerDelegate(
      initialTime: initial,
    );

    final picker = BrnMultiDataPicker(
      context: context,
      title: '选择时间',
      delegate: delegate,
      confirmClick: (selectedIndexList) {
        if (selectedIndexList.length == 3) {
          final hour = selectedIndexList[0] as int;
          final minute = selectedIndexList[1] as int;
          final second = selectedIndexList[2] as int;
          final selectedTime = DateTime(
            now.year,
            now.month,
            now.day,
            hour,
            minute,
            second,
          );
          onConfirm(selectedTime);
        }
      },
    );

    picker.show();
  }

  /// 格式化日期为 yyyy-MM-dd
  static String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// 格式化日期为中文格式 yyyy年MM月dd日
  static String formatDateChinese(DateTime date) {
    return '${date.year}年${date.month.toString().padLeft(2, '0')}月${date.day.toString().padLeft(2, '0')}日';
  }

  /// 格式化日期时间为 yyyy-MM-dd HH:mm:ss
  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }

  /// 格式化日期时间为 yyyy-MM-dd HH:mm
  static String formatDateTimeShort(DateTime dateTime) {
    return '${formatDate(dateTime)} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  /// 格式化时间为 HH:mm:ss
  static String formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}';
  }

  /// 格式化时间为 HH:mm
  static String formatTimeShort(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  /// 解析日期字符串
  static DateTime? parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    return DateTime.tryParse(dateStr);
  }
}

/// 日期选择器数据适配器（年月日）
class _DatePickerDelegate extends BrnMultiDataPickerDelegate {
  final DateTime initialDate;
  final DateTime minDate;
  final DateTime maxDate;

  late int _selectedYear;
  late int _selectedMonth;

  _DatePickerDelegate({
    required this.initialDate,
    required this.minDate,
    required this.maxDate,
  }) {
    _selectedYear = initialDate.year;
    _selectedMonth = initialDate.month;
  }

  @override
  int numberOfComponent() {
    return 3; // 年、月、日三列
  }

  @override
  int numberOfRowsInComponent(int component) {
    switch (component) {
      case 0: // 年
        return maxDate.year - minDate.year + 1;
      case 1: // 月
        return 12;
      case 2: // 日
        return _getDaysInMonth(_selectedYear, _selectedMonth);
      default:
        return 0;
    }
  }

  @override
  String titleForRowInComponent(int component, int index) {
    switch (component) {
      case 0: // 年
        return '${minDate.year + index}年';
      case 1: // 月
        return '${index + 1}月';
      case 2: // 日
        return '${index + 1}日';
      default:
        return '';
    }
  }

  @override
  double? rowHeightForComponent(int component) {
    return 44.0;
  }

  @override
  void selectRowInComponent(int component, int row) {
    switch (component) {
      case 0: // 年
        _selectedYear = minDate.year + row;
        break;
      case 1: // 月
        _selectedMonth = row + 1;
        break;
    }
  }

  @override
  int initSelectedRowForComponent(int component) {
    switch (component) {
      case 0: // 年
        return initialDate.year - minDate.year;
      case 1: // 月
        return initialDate.month - 1;
      case 2: // 日
        return initialDate.day - 1;
      default:
        return 0;
    }
  }

  /// 获取指定年月的天数
  int _getDaysInMonth(int year, int month) {
    if (month == 2) {
      // 闰年判断
      if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
        return 29;
      }
      return 28;
    } else if (month == 4 || month == 6 || month == 9 || month == 11) {
      return 30;
    }
    return 31;
  }
}

/// 日期时间选择器数据适配器（年月日 时分）
class _DateTimePickerDelegate extends BrnMultiDataPickerDelegate {
  final DateTime initialDateTime;
  final DateTime minDateTime;
  final DateTime maxDateTime;

  late int _selectedYear;
  late int _selectedMonth;

  _DateTimePickerDelegate({
    required this.initialDateTime,
    required this.minDateTime,
    required this.maxDateTime,
  }) {
    _selectedYear = initialDateTime.year;
    _selectedMonth = initialDateTime.month;
  }

  @override
  int numberOfComponent() {
    return 5; // 年、月、日、时、分五列
  }

  @override
  int numberOfRowsInComponent(int component) {
    switch (component) {
      case 0: // 年
        return maxDateTime.year - minDateTime.year + 1;
      case 1: // 月
        return 12;
      case 2: // 日
        return _getDaysInMonth(_selectedYear, _selectedMonth);
      case 3: // 时
        return 24;
      case 4: // 分
        return 60;
      default:
        return 0;
    }
  }

  @override
  String titleForRowInComponent(int component, int index) {
    switch (component) {
      case 0: // 年
        return '${minDateTime.year + index}年';
      case 1: // 月
        return '${index + 1}月';
      case 2: // 日
        return '${index + 1}日';
      case 3: // 时
        return '${index.toString().padLeft(2, '0')}时';
      case 4: // 分
        return '${index.toString().padLeft(2, '0')}分';
      default:
        return '';
    }
  }

  @override
  double? rowHeightForComponent(int component) {
    return 44.0;
  }

  @override
  void selectRowInComponent(int component, int row) {
    switch (component) {
      case 0: // 年
        _selectedYear = minDateTime.year + row;
        break;
      case 1: // 月
        _selectedMonth = row + 1;
        break;
    }
  }

  @override
  int initSelectedRowForComponent(int component) {
    switch (component) {
      case 0: // 年
        return initialDateTime.year - minDateTime.year;
      case 1: // 月
        return initialDateTime.month - 1;
      case 2: // 日
        return initialDateTime.day - 1;
      case 3: // 时
        return initialDateTime.hour;
      case 4: // 分
        return initialDateTime.minute;
      default:
        return 0;
    }
  }

  /// 获取指定年月的天数
  int _getDaysInMonth(int year, int month) {
    if (month == 2) {
      if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
        return 29;
      }
      return 28;
    } else if (month == 4 || month == 6 || month == 9 || month == 11) {
      return 30;
    }
    return 31;
  }
}

/// 时间选择器数据适配器（时分秒）
class _TimePickerDelegate extends BrnMultiDataPickerDelegate {
  final DateTime initialTime;

  _TimePickerDelegate({
    required this.initialTime,
  });

  @override
  int numberOfComponent() {
    return 3; // 时、分、秒三列
  }

  @override
  int numberOfRowsInComponent(int component) {
    switch (component) {
      case 0: // 时
        return 24;
      case 1: // 分
        return 60;
      case 2: // 秒
        return 60;
      default:
        return 0;
    }
  }

  @override
  String titleForRowInComponent(int component, int index) {
    switch (component) {
      case 0: // 时
        return '${index.toString().padLeft(2, '0')}时';
      case 1: // 分
        return '${index.toString().padLeft(2, '0')}分';
      case 2: // 秒
        return '${index.toString().padLeft(2, '0')}秒';
      default:
        return '';
    }
  }

  @override
  double? rowHeightForComponent(int component) {
    return 44.0;
  }

  @override
  void selectRowInComponent(int component, int row) {
    // 时间选择器不需要联动
  }

  @override
  int initSelectedRowForComponent(int component) {
    switch (component) {
      case 0: // 时
        return initialTime.hour;
      case 1: // 分
        return initialTime.minute;
      case 2: // 秒
        return initialTime.second;
      default:
        return 0;
    }
  }
}
