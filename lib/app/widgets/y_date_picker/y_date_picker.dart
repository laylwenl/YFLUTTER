import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// 通用日期选择器
///
/// 基于原生的 CupertinoDatePicker 配合 BottomSheet 实现类似滚轮选择的效果，
/// 去除对原体系第三方组件的依赖。
class YDatePicker {
  /// 显示日期选择器（年月）
  static void showDatePicker({
    required BuildContext context,
    required Function(DateTime) onConfirm,
    DateTime? initialDate,
    DateTime? minDate,
    DateTime? maxDate,
  }) {
    final initial = initialDate ?? DateTime.now();
    final min = minDate ?? DateTime(1970, 1, 1);
    final max = maxDate ?? DateTime(2100, 12, 31);
    
    DateTime selectedDate = initial;

    _showBottomSheet(
      context: context,
      title: '选择日期',
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: initial,
        minimumDate: min,
        maximumDate: max,
        use24hFormat: true,
        onDateTimeChanged: (DateTime newDate) {
          selectedDate = newDate;
        },
      ),
      onConfirm: () => onConfirm(selectedDate),
    );
  }

  /// 显示日期时间选择器（年月日 时分）
  static void showDateTimePicker({
    required BuildContext context,
    required Function(DateTime) onConfirm,
    DateTime? initialDateTime,
    DateTime? minDateTime,
    DateTime? maxDateTime,
  }) {
    final initial = initialDateTime ?? DateTime.now();
    final min = minDateTime ?? DateTime(1970, 1, 1);
    final max = maxDateTime ?? DateTime(2100, 12, 31);

    DateTime selectedDate = initial;

    _showBottomSheet(
      context: context,
      title: '选择日期时间',
      child: CupertinoDatePicker(
        mode: CupertinoDatePickerMode.dateAndTime,
        initialDateTime: initial,
        minimumDate: min,
        maximumDate: max,
        use24hFormat: true,
        onDateTimeChanged: (DateTime newDate) {
          selectedDate = newDate;
        },
      ),
      onConfirm: () => onConfirm(selectedDate),
    );
  }

  /// 显示时间选择器（时分秒）
  static void showTimePicker({
    required BuildContext context,
    required Function(DateTime) onConfirm,
    DateTime? initialTime,
  }) {
    final initial = initialTime ?? DateTime.now();
    DateTime selectedTime = initial;

    _showBottomSheet(
      context: context,
      title: '选择时间',
      child: CupertinoTimerPicker(
        mode: CupertinoTimerPickerMode.hms,
        initialTimerDuration: Duration(
          hours: initial.hour,
          minutes: initial.minute,
          seconds: initial.second,
        ),
        onTimerDurationChanged: (Duration newDuration) {
          final now = DateTime.now();
          selectedTime = DateTime(
            now.year,
            now.month,
            now.day,
            newDuration.inHours,
            newDuration.inMinutes % 60,
            newDuration.inSeconds % 60,
          );
        },
      ),
      onConfirm: () => onConfirm(selectedTime),
    );
  }

  static void _showBottomSheet({
    required BuildContext context,
    required String title,
    required Widget child,
    required VoidCallback onConfirm,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext ctx) {
        return Container(
          height: 300,
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            children: [
              // 顶部操作栏
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('取消', style: TextStyle(color: Colors.grey)),
                    ),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        onConfirm();
                        Navigator.of(ctx).pop();
                      },
                      child: Text('确定', style: TextStyle(color: Theme.of(context).primaryColor)),
                    ),
                  ],
                ),
              ),
              const Divider(),
              // 滚轮区域
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }

  // 下面这些保留原来的静态格式化方法以便兼容现有的调用代码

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
