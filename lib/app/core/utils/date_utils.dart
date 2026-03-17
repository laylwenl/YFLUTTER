/// 日期工具类
class DateUtils {
  /// 格式化生产日期显示
  static String formatProductionDate(String? createdAt, String? expiresAt) {
    if (createdAt == null || createdAt.isEmpty) {
      return '-';
    }
    if (expiresAt == null || expiresAt.isEmpty) {
      return '$createdAt 至 无固定期限';
    }
    return '$createdAt 至 $expiresAt';
  }

  /// 计算保质期
  static String? calculateShelfLife(String? createdAt, String? expiresAt) {
    if (createdAt == null || expiresAt == null) {
      return null;
    }

    try {
      final created = DateTime.parse(createdAt);
      final expires = DateTime.parse(expiresAt);
      final difference = expires.difference(created);

      if (difference.inDays >= 365) {
        return '${(difference.inDays / 365).floor()}年';
      } else if (difference.inDays >= 30) {
        return '${(difference.inDays / 30).floor()}个月';
      } else {
        return '${difference.inDays}天';
      }
    } catch (e) {
      return null;
    }
  }

  /// 格式化日期字符串
  static String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) {
      return '-';
    }
    try {
      final date = DateTime.parse(dateStr);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr;
    }
  }
}
