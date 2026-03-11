/// 表单验证工具类
class ValidatorUtil {
  /// 验证手机号
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入手机号';
    }
    final phoneRegex = RegExp(r'^1[3-9]\d{9}$');
    if (!phoneRegex.hasMatch(value)) {
      return '请输入正确的手机号';
    }
    return null;
  }

  /// 验证固定电话（支持区号）
  static String? validateTelephone(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入电话号码';
    }
    // 支持格式：010-12345678、0755-1234567、12345678
    final telephoneRegex = RegExp(r'^(\d{3,4}-)?\d{7,8}$');
    if (!telephoneRegex.hasMatch(value)) {
      return '请输入正确的电话号码';
    }
    return null;
  }

  /// 验证邮箱
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入邮箱';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return '请输入正确的邮箱地址';
    }
    return null;
  }

  /// 验证密码（至少6位）
  static String? validatePassword(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) {
      return '请输入密码';
    }
    if (value.length < minLength) {
      return '密码至少需要$minLength位';
    }
    return null;
  }

  /// 验证强密码（必须包含大写、小写字母和数字）
  static String? validateStrongPassword(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) {
      return '请输入密码';
    }
    if (value.length < minLength) {
      return '密码至少需要$minLength位';
    }
    // 必须包含大写字母、小写字母和数字
    if (!RegExp(r'(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value)) {
      return '密码需包含大写、小写字母和数字';
    }
    return null;
  }

  /// 验证确认密码
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return '请再次输入密码';
    }
    if (value != password) {
      return '两次输入的密码不一致';
    }
    return null;
  }

  /// 验证用户名（4-20位字母、数字、下划线）
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入用户名';
    }
    if (value.length < 4 || value.length > 20) {
      return '用户名长度为4-20位';
    }
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!usernameRegex.hasMatch(value)) {
      return '用户名只能包含字母、数字和下划线';
    }
    return null;
  }

  /// 验证身份证号（18位）
  static String? validateIdCard(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入身份证号';
    }
    final idCardRegex = RegExp(r'^\d{17}[\dXx]$');
    if (!idCardRegex.hasMatch(value)) {
      return '请输入正确的18位身份证号';
    }
    return null;
  }

  /// 验证统一社会信用代码（18位）
  static String? validateCreditCode(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入统一社会信用代码';
    }
    if (value.length != 18) {
      return '统一社会信用代码必须为18位';
    }
    final creditCodeRegex = RegExp(
      r'^[0-9A-HJ-NPQRTUWXY]{2}\d{6}[0-9A-HJ-NPQRTUWXY]{10}$',
    );
    if (!creditCodeRegex.hasMatch(value)) {
      return '请输入正确的统一社会信用代码';
    }
    return null;
  }

  /// 验证营业执照注册号（15位）
  static String? validateBusinessLicense(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入营业执照注册号';
    }
    if (value.length != 15) {
      return '营业执照注册号必须为15位';
    }
    final licenseRegex = RegExp(r'^\d{15}$');
    if (!licenseRegex.hasMatch(value)) {
      return '请输入正确的营业执照注册号';
    }
    return null;
  }

  /// 验证必填项
  static String? validateRequired(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null ? '$fieldName不能为空' : '填项不能为空';
    }
    return null;
  }

  /// 验证数字
  static String? validateNumber(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '请输入${fieldName ?? '数字'}';
    }
    final number = num.tryParse(value);
    if (number == null) {
      return '请输入有效的数字';
    }
    return null;
  }

  /// 验证正整数
  static String? validatePositiveInteger(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '请输入${fieldName ?? '数字'}';
    }
    final number = int.tryParse(value);
    if (number == null || number <= 0) {
      return '请输入大于0的整数';
    }
    return null;
  }

  /// 验证正数（包括小数）
  static String? validatePositiveNumber(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '请输入${fieldName ?? '数字'}';
    }
    final number = num.tryParse(value);
    if (number == null || number <= 0) {
      return '请输入大于0的数字';
    }
    return null;
  }

  /// 验证数字范围
  static String? validateNumberRange(
    String? value, {
    num? min,
    num? max,
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return '请输入${fieldName ?? '数字'}';
    }
    final number = num.tryParse(value);
    if (number == null) {
      return '请输入有效的数字';
    }
    if (min != null && number < min) {
      return '${fieldName ?? '数字'}不能小于$min';
    }
    if (max != null && number > max) {
      return '${fieldName ?? '数字'}不能大于$max';
    }
    return null;
  }

  /// 验证长度范围
  static String? validateLength(
    String? value, {
    int? minLength,
    int? maxLength,
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return '请输入${fieldName ?? '内容'}';
    }
    if (minLength != null && value.length < minLength) {
      return '${fieldName ?? '内容'}至少需要$minLength个字符';
    }
    if (maxLength != null && value.length > maxLength) {
      return '${fieldName ?? '内容'}最多$maxLength个字符';
    }
    return null;
  }

  /// 验证固定长度
  static String? validateFixedLength(
    String? value,
    int length, {
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return '请输入${fieldName ?? '内容'}';
    }
    if (value.length != length) {
      return '${fieldName ?? '内容'}必须为$length位';
    }
    return null;
  }

  /// 验证URL
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入URL';
    }
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$',
    );
    if (!urlRegex.hasMatch(value)) {
      return '请输入正确的URL';
    }
    return null;
  }

  /// 验证IP地址
  static String? validateIpAddress(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入IP地址';
    }
    final ipRegex = RegExp(
      r'^((25[0-5]|2[0-4]\d|[01]?\d\d?)\.){3}(25[0-5]|2[0-4]\d|[01]?\d\d?)$',
    );
    if (!ipRegex.hasMatch(value)) {
      return '请输入正确的IP地址';
    }
    return null;
  }

  /// 验证中文姓名
  static String? validateChineseName(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入姓名';
    }
    final nameRegex = RegExp(r'^[\u4e00-\u9fa5]{2,10}$');
    if (!nameRegex.hasMatch(value)) {
      return '请输入2-10位中文姓名';
    }
    return null;
  }

  /// 验证银行卡号（16-19位）
  static String? validateBankCard(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入银行卡号';
    }
    final bankCardRegex = RegExp(r'^\d{16,19}$');
    if (!bankCardRegex.hasMatch(value)) {
      return '请输入正确的银行卡号';
    }
    return null;
  }

  /// 验证车牌号
  static String? validateCarNumber(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入车牌号';
    }
    // 支持新能源车牌和普通车牌
    final carNumberRegex = RegExp(
      r'^[京津沪渝冀豫云辽黑湘皖鲁新苏浙赣鄂桂甘晋蒙陕吉闽贵粤青藏川宁琼使领][A-Z][A-HJ-NP-Z0-9]{4,5}[A-HJ-NP-Z0-9挂学警港澳]$',
    );
    if (!carNumberRegex.hasMatch(value)) {
      return '请输入正确的车牌号';
    }
    return null;
  }

  /// 验证邮政编码
  static String? validatePostalCode(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入邮政编码';
    }
    final postalCodeRegex = RegExp(r'^\d{6}$');
    if (!postalCodeRegex.hasMatch(value)) {
      return '请输入正确的6位邮政编码';
    }
    return null;
  }

  /// 验证QQ号
  static String? validateQQ(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入QQ号';
    }
    final qqRegex = RegExp(r'^[1-9]\d{4,10}$');
    if (!qqRegex.hasMatch(value)) {
      return '请输入正确的QQ号';
    }
    return null;
  }

  /// 验证微信号
  static String? validateWechat(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入微信号';
    }
    // 微信号规则：6-20位，字母开头，可包含字母、数字、-、_
    final wechatRegex = RegExp(r'^[a-zA-Z][-_a-zA-Z0-9]{5,19}$');
    if (!wechatRegex.hasMatch(value)) {
      return '请输入正确的微信号';
    }
    return null;
  }

  /// 自定义正则验证
  static String? validateCustom(
    String? value,
    String pattern, {
    String? errorMessage,
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return '请输入${fieldName ?? '内容'}';
    }
    final regex = RegExp(pattern);
    if (!regex.hasMatch(value)) {
      return errorMessage ?? '格式不正确';
    }
    return null;
  }
}
