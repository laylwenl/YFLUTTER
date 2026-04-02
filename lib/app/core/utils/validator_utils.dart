/// 验证工具类
abstract class ValidatorUtils {
  /// 验证手机号（中国大陆）
  static bool isPhone(String value) => RegExp(r'^1[3-9]\d{9}$').hasMatch(value);

  /// 验证邮箱
  static bool isEmail(String value) => RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$').hasMatch(value);

  /// 验证身份证号（18位）
  static bool isIdCard(String value) => RegExp(r'^\d{17}[\dXx]$').hasMatch(value);

  /// 验证密码强度（至少8位，包含字母和数字）
  static bool isStrongPassword(String value) {
    if (value.length < 8) return false;
    return RegExp(r'[a-zA-Z]').hasMatch(value) && RegExp(r'\d').hasMatch(value);
  }

  /// 验证 URL
  static bool isUrl(String value) {
    try {
      final uri = Uri.parse(value);
      return uri.hasScheme && uri.hasAuthority;
    } catch (_) {
      return false;
    }
  }

  /// 验证是否为空
  static bool isEmpty(String? value) => value == null || value.trim().isEmpty;

  /// 验证是否不为空
  static bool isNotEmpty(String? value) => !isEmpty(value);

  /// 验证数字
  static bool isNumeric(String value) => RegExp(r'^\d+(\.\d+)?$').hasMatch(value);

  /// 验证整数
  static bool isInteger(String value) => RegExp(r'^\d+$').hasMatch(value);

  /// 验证中文
  static bool isChinese(String value) => RegExp(r'^[\u4e00-\u9fa5]+$').hasMatch(value);

  // ─── 表单验证（返回错误信息，null 表示通过）─────────────────────────────

  static String? validateRequired(String? value, {String? label}) {
    if (isEmpty(value)) return '${label ?? '此项'}不能为空';
    return null;
  }

  static String? validatePhone(String? value) {
    if (isEmpty(value)) return '请输入手机号';
    if (!isPhone(value!)) return '请输入正确的手机号';
    return null;
  }

  static String? validateEmail(String? value) {
    if (isEmpty(value)) return '请输入邮箱';
    if (!isEmail(value!)) return '请输入正确的邮箱格式';
    return null;
  }

  static String? validatePassword(String? value) {
    if (isEmpty(value)) return '请输入密码';
    if (value!.length < 8) return '密码至少8位';
    if (!isStrongPassword(value)) return '密码需包含字母和数字';
    return null;
  }
}
