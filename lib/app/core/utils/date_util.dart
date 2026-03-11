import 'package:intl/intl.dart';

/// 日期工具类
class DateUtil {
  /// 默认日期格式
  static const String defaultDateFormat = 'yyyy-MM-dd';

  /// 默认日期时间格式
  static const String defaultDateTimeFormat = 'yyyy-MM-dd HH:mm:ss';

  /// 默认时间格式
  static const String defaultTimeFormat = 'HH:mm:ss';

  /// 格式化日期
  static String formatDate(
    DateTime? dateTime, {
    String format = defaultDateFormat,
  }) {
    if (dateTime == null) return '';
    return DateFormat(format).format(dateTime);
  }

  /// 格式化日期时间
  static String formatDateTime(
    DateTime? dateTime, {
    String format = defaultDateTimeFormat,
  }) {
    if (dateTime == null) return '';
    return DateFormat(format).format(dateTime);
  }

  /// 格式化时间
  static String formatTime(
    DateTime? dateTime, {
    String format = defaultTimeFormat,
  }) {
    if (dateTime == null) return '';
    return DateFormat(format).format(dateTime);
  }

  /// 解析日期字符串
  static DateTime? parseDate(String? dateStr, {String? format}) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      if (format != null) {
        return DateFormat(format).parse(dateStr);
      }
      return DateTime.parse(dateStr);
    } catch (e) {
      return null;
    }
  }

  /// 获取当前日期字符串
  static String getCurrentDate({String format = defaultDateFormat}) {
    return formatDate(DateTime.now(), format: format);
  }

  /// 获取当前日期时间字符串
  static String getCurrentDateTime({String format = defaultDateTimeFormat}) {
    return formatDateTime(DateTime.now(), format: format);
  }

  /// 获取当前时间字符串
  static String getCurrentTime({String format = defaultTimeFormat}) {
    return formatTime(DateTime.now(), format: format);
  }

  /// 计算两个日期之间的天数差
  static int daysBetween(DateTime from, DateTime to) {
    from = DateTime(from.year, from.month, from.day);
    to = DateTime(to.year, to.month, to.day);
    return (to.difference(from).inHours / 24).round();
  }

  /// 判断是否是今天
  static bool isToday(DateTime? dateTime) {
    if (dateTime == null) return false;
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  /// 判断是否是昨天
  static bool isYesterday(DateTime? dateTime) {
    if (dateTime == null) return false;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return dateTime.year == yesterday.year &&
        dateTime.month == yesterday.month &&
        dateTime.day == yesterday.day;
  }

  /// 判断是否是本周
  static bool isThisWeek(DateTime? dateTime) {
    if (dateTime == null) return false;
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    return dateTime.isAfter(weekStart) && dateTime.isBefore(weekEnd);
  }

  /// 判断是否是本月
  static bool isThisMonth(DateTime? dateTime) {
    if (dateTime == null) return false;
    final now = DateTime.now();
    return dateTime.year == now.year && dateTime.month == now.month;
  }

  /// 判断是否是本年
  static bool isThisYear(DateTime? dateTime) {
    if (dateTime == null) return false;
    final now = DateTime.now();
    return dateTime.year == now.year;
  }

  /// 获取友好的时间描述（刚刚、几分钟前、几小时前等）
  static String getFriendlyTime(DateTime? dateTime) {
    if (dateTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else if (isThisYear(dateTime)) {
      return formatDate(dateTime, format: 'MM-dd');
    } else {
      return formatDate(dateTime);
    }
  }

  /// 计算年龄
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  /// 获取月份的第一天
  static DateTime getFirstDayOfMonth(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, 1);
  }

  /// 获取月份的最后一天
  static DateTime getLastDayOfMonth(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month + 1, 0);
  }

  /// 获取周的第一天（周一）
  static DateTime getFirstDayOfWeek(DateTime dateTime) {
    return dateTime.subtract(Duration(days: dateTime.weekday - 1));
  }

  /// 获取周的最后一天（周日）
  static DateTime getLastDayOfWeek(DateTime dateTime) {
    return dateTime.add(Duration(days: 7 - dateTime.weekday));
  }

  /// 判断日期是否在范围内
  static bool isInRange(DateTime date, DateTime start, DateTime end) {
    return date.isAfter(start) && date.isBefore(end) ||
        date.isAtSameMomentAs(start) ||
        date.isAtSameMomentAs(end);
  }

  /// 格式化时长（秒转为 HH:mm:ss）
  static String formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }

  /// 解析时长字符串为秒数
  static int parseDuration(String duration) {
    final parts = duration.split(':');
    if (parts.length == 3) {
      return int.parse(parts[0]) * 3600 +
          int.parse(parts[1]) * 60 +
          int.parse(parts[2]);
    } else if (parts.length == 2) {
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }
    return 0;
  }
}
