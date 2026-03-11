import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';

/// 通用日历选择器
/// 
/// 基于 Bruno 的 BrnCalendarView 封装
class CommonCalendarPicker {
  /// 显示单选日历
  static Future<DateTime?> showSingleCalendar({
    required BuildContext context,
    String title = '选择日期',
    DateTime? initialDate,
    DateTime? minDate,
    DateTime? maxDate,
    Function(DateTime)? onConfirm,
  }) async {
    DateTime? selectedDate;
    final now = DateTime.now();
    
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Column(
            children: [
              // 顶部标题栏
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFF1F6FF), width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        '取消',
                        style: TextStyle(color: Color(0xFF666666), fontSize: 16),
                      ),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        if (selectedDate != null) {
                          if (onConfirm != null) {
                            onConfirm(selectedDate!);
                          }
                        }
                        Navigator.pop(context);
                      },
                      child: const Text(
                        '确定',
                        style: TextStyle(color: Color(0xFF3C9CFF), fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              // 日历视图
              Expanded(
                child: BrnCalendarView(
                  selectMode: SelectMode.single,
                  displayMode: DisplayMode.month,
                  showControllerBar: true,
                  initStartSelectedDate: initialDate,
                  initDisplayDate: initialDate ?? now,
                  minDate: minDate ?? DateTime(now.year - 50, 1, 1),
                  maxDate: maxDate ?? DateTime(now.year + 50, 12, 31),
                  dateChange: (date) {
                    selectedDate = date;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    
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
    DateTime? selectedStartDate;
    DateTime? selectedEndDate;
    final now = DateTime.now();
    
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Column(
            children: [
              // 顶部标题栏
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFF1F6FF), width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        '取消',
                        style: TextStyle(color: Color(0xFF666666), fontSize: 16),
                      ),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        if (onConfirm != null) {
                          onConfirm(selectedStartDate, selectedEndDate);
                        }
                        Navigator.pop(context);
                      },
                      child: const Text(
                        '确定',
                        style: TextStyle(color: Color(0xFF3C9CFF), fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              // 日历视图
              Expanded(
                child: BrnCalendarView(
                  selectMode: SelectMode.range,
                  displayMode: DisplayMode.month,
                  showControllerBar: true,
                  initStartSelectedDate: initialStartDate,
                  initEndSelectedDate: initialEndDate,
                  initDisplayDate: initialStartDate ?? now,
                  minDate: minDate ?? DateTime(now.year - 50, 1, 1),
                  maxDate: maxDate ?? DateTime(now.year + 50, 12, 31),
                  rangeDateChange: (range) {
                    selectedStartDate = range.start;
                    selectedEndDate = range.end;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    
    return {
      'startDate': selectedStartDate,
      'endDate': selectedEndDate,
    };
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
