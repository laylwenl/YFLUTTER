/// 字符串工具类
abstract class StringUtils {
  /// 首字母大写
  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  /// 驼峰转下划线
  static String toSnakeCase(String value) => value
      .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m.group(0)!.toLowerCase()}')
      .replaceFirst(RegExp(r'^_'), '');

  /// 下划线转驼峰
  static String toCamelCase(String value) {
    final parts = value.split('_');
    return parts.first + parts.skip(1).map((p) => capitalize(p)).join();
  }

  /// 截断字符串
  static String truncate(String value, int maxLength, {String ellipsis = '...'}) {
    if (value.length <= maxLength) return value;
    return '${value.substring(0, maxLength)}$ellipsis';
  }

  /// 隐藏手机号中间4位
  static String maskPhone(String phone) {
    if (phone.length != 11) return phone;
    return '${phone.substring(0, 3)}****${phone.substring(7)}';
  }

  /// 隐藏邮箱
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return email;
    return '${name[0]}***${name[name.length - 1]}@$domain';
  }

  /// 是否为空或仅空白
  static bool isBlank(String? value) => value == null || value.trim().isEmpty;

  /// 移除所有空白字符
  static String removeWhitespace(String value) => value.replaceAll(RegExp(r'\s+'), '');

  /// 数字格式化（添加千分位）
  static String formatNumber(num value) {
    final parts = value.toString().split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m.group(1)},',
    );
    return parts.length > 1 ? '$intPart.${parts[1]}' : intPart;
  }
}
