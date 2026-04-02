import 'package:flutter/material.dart';

/// 通用日历选择器
/// 
/// 基于 Flutter Material [showDatePicker] 和 [showDateRangePicker] 封装
class YCalendarPicker {
  /// 显示单选日历
  static Future<DateTime?> showSingleCalendar({
    required BuildContext context,
    String title = '选择日期',
    DateTime? initialDate,
    DateTime? minDate,
    DateTime? maxDate,
    Function(DateTime)? onConfirm,
  }) async {
    final now = DateTime.now();
    
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: minDate ?? DateTime(now.year - 50, 1, 1),
      lastDate: maxDate ?? DateTime(now.year + 50, 12, 31),
      helpText: title,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );

    if (selectedDate != null && onConfirm != null) {
      onConfirm(selectedDate);
    }
    
    return selectedDate;
  }

  /// 显示范围选择日历
  static Future<Map<String, DateTime?>?> showRangeCalendar({
    required BuildContext context,
    String title = '选择日期范围',
    DateTime? initialStartDate,
    DateTime? initialEndDate,
    DateTime? minDate,
    DateTime? maxDate,
    Function(DateTime?, DateTime?)? onConfirm,
  }) async {
    final now = DateTime.now();
    
    final DateTimeRange? selectedRange = await showDateRangePicker(
      context: context,
      initialDateRange: (initialStartDate != null && initialEndDate != null)
          ? DateTimeRange(start: initialStartDate, end: initialEndDate)
          : null,
      firstDate: minDate ?? DateTime(now.year - 50, 1, 1),
      lastDate: maxDate ?? DateTime(now.year + 50, 12, 31),
      helpText: title,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context),
          child: child!,
        );
      },
    );

    if (selectedRange != null) {
      if (onConfirm != null) {
        onConfirm(selectedRange.start, selectedRange.end);
      }
      return {
        'startDate': selectedRange.start,
        'endDate': selectedRange.end,
      };
    }
    
    return null;
  }

  /// 格式化日期为 yyyy-MM-dd
  static String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// 格式化日期为中文格式 yyyy年MM月dd日
  static String formatDateChinese(DateTime date) {
    return '${date.year}年${date.month.toString().padLeft(2, '0')}月${date.day.toString().padLeft(2, '0')}日';
  }

  /// 解析日期字符串
  static DateTime? parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    return DateTime.tryParse(dateStr);
  }
}
