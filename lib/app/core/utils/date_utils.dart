import 'package:intl/intl.dart';

/// 日期时间工具类
abstract class AppDateUtils {
  static const _defaultPattern = 'yyyy-MM-dd';
  static const _datetimePattern = 'yyyy-MM-dd HH:mm:ss';

  /// 格式化日期
  static String format(DateTime date, {String pattern = _defaultPattern}) =>
      DateFormat(pattern).format(date);

  /// 格式化为日期时间字符串
  static String formatDateTime(DateTime date) => DateFormat(_datetimePattern).format(date);

  /// 解析日期字符串
  static DateTime? parse(String value, {String pattern = _defaultPattern}) {
    try {
      return DateFormat(pattern).parse(value);
    } catch (_) {
      return null;
    }
  }

  /// 是否是今天
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  /// 两个日期相差天数
  static int daysBetween(DateTime from, DateTime to) => to.difference(from).inDays.abs();

  /// 获取月份第一天
  static DateTime firstDayOfMonth(DateTime date) => DateTime(date.year, date.month);

  /// 获取月份最后一天
  static DateTime lastDayOfMonth(DateTime date) => DateTime(date.year, date.month + 1, 0);

  /// 时间戳转 DateTime
  static DateTime fromTimestamp(int timestamp) => DateTime.fromMillisecondsSinceEpoch(timestamp);

  /// DateTime 转时间戳
  static int toTimestamp(DateTime date) => date.millisecondsSinceEpoch;

  /// 友好时间显示（刚刚、x分钟前、x小时前等）
  static String timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 30) return '${diff.inDays}天前';
    return format(date);
  }
}
