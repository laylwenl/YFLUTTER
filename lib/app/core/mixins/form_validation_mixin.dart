import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 表单校验 Mixin
///
/// 提供统一的表单字段校验功能，支持实时校验和错误提示
///
/// 使用方法：
/// ```dart
/// class MyController extends GetxController with FormValidationMixin {
///   @override
///   void onInit() {
///     super.onInit();
///     // 添加字段校验
///     addFieldValidation('phone', phoneController, validatePhone);
///   }
/// }
/// ```
mixin FormValidationMixin on GetxController {
  /// 字段错误映射表
  final fieldErrors = <String, RxnString>{};

  /// 字段校验器映射表
  final _validators = <String, String? Function()>{};

  /// 字段监听器映射表（用于清理）
  final _listeners = <String, VoidCallback>{};

  /// 添加字段校验
  ///
  /// [fieldName] 字段名称
  /// [controller] TextEditingController
  /// [validator] 校验函数，返回错误信息，null 表示校验通过
  void addFieldValidation(
    String fieldName,
    TextEditingController controller,
    String? Function() validator,
  ) {
    // 初始化错误状态
    if (!fieldErrors.containsKey(fieldName)) {
      fieldErrors[fieldName] = RxnString();
    }

    // 保存校验器
    _validators[fieldName] = validator;

    // 创建监听器 - 实时校验
    void listener() {
      fieldErrors[fieldName]?.value = validator();
    }

    // 保存监听器引用
    _listeners[fieldName] = listener;

    // 添加监听
    controller.addListener(listener);
  }

  /// 添加选择字段校验（如日期选择、下拉选择等）
  ///
  /// [fieldName] 字段名称
  /// [getValue] 获取字段值的函数
  /// [validator] 校验函数
  void addSelectFieldValidation(
    String fieldName,
    dynamic Function() getValue,
    String? Function() validator,
  ) {
    // 初始化错误状态
    if (!fieldErrors.containsKey(fieldName)) {
      fieldErrors[fieldName] = RxnString();
    }

    // 保存校验器
    _validators[fieldName] = validator;

    // 不在初始化时显示错误，只在用户交互时显示
  }

  /// 清空指定字段的错误
  void clearFieldError(String fieldName) {
    fieldErrors[fieldName]?.value = null;
  }

  /// 清空所有字段的错误
  void clearAllErrors() {
    for (var error in fieldErrors.values) {
      error.value = null;
    }
  }

  /// 获取字段错误
  String? getFieldError(String fieldName) {
    return fieldErrors[fieldName]?.value;
  }

  /// 获取字段错误列表（用于 CommonFormItem 的 rules 参数）
  List<String>? getFieldRules(String fieldName) {
    final error = fieldErrors[fieldName]?.value;
    return error != null ? [error] : null;
  }

  /// 校验所有字段
  ///
  /// 返回 true 表示所有字段校验通过，false 表示有字段校验失败
  bool validateAllFields() {
    bool isValid = true;

    for (var entry in _validators.entries) {
      final fieldName = entry.key;
      final validator = entry.value;
      final error = validator();

      fieldErrors[fieldName]?.value = error;

      if (error != null) {
        isValid = false;
      }
    }

    return isValid;
  }

  /// 校验单个字段
  ///
  /// 返回 true 表示字段校验通过，false 表示校验失败
  bool validateField(String fieldName) {
    final validator = _validators[fieldName];
    if (validator == null) return true;

    final error = validator();
    fieldErrors[fieldName]?.value = error;

    return error == null;
  }

  /// 移除字段校验
  void removeFieldValidation(
    String fieldName,
    TextEditingController controller,
  ) {
    final listener = _listeners[fieldName];
    if (listener != null) {
      controller.removeListener(listener);
      _listeners.remove(fieldName);
    }
    _validators.remove(fieldName);
    fieldErrors.remove(fieldName);
  }

  /// 清理所有监听器
  @override
  void onClose() {
    // 清理监听器在各自的控制器中处理
    super.onClose();
  }
}

/// 常用校验函数
class FormValidators {
  /// 必填校验
  static String? Function() required(
    dynamic Function() getValue, {
    String? fieldName,
  }) {
    return () {
      final value = getValue();
      if (value == null || value.toString().trim().isEmpty) {
        return fieldName != null ? '请输入$fieldName' : '此项为必填项';
      }
      return null;
    };
  }

  /// 手机号校验
  static String? Function() phone(TextEditingController controller) {
    return () {
      final value = controller.text.trim();
      if (value.isEmpty) return '请输入手机号';
      if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(value)) {
        return '请输入正确的手机号';
      }
      return null;
    };
  }

  /// 密码校验（8-12位，含大小写字母、数字和特殊字符）
  static String? Function() password(TextEditingController controller) {
    return () {
      final value = controller.text;
      if (value.isEmpty) return '请输入密码';
      if (value.length < 8 || value.length > 12) {
        return '密码长度需为8-12位';
      }
      if (!RegExp(
        r'(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>])',
      ).hasMatch(value)) {
        return '必须包含大小写字母、数字和特殊字符';
      }
      return null;
    };
  }

  /// 确认密码校验
  static String? Function() confirmPassword(
    TextEditingController passwordController,
    TextEditingController confirmController,
  ) {
    return () {
      final password = passwordController.text;
      final confirm = confirmController.text;
      if (confirm.isEmpty) return '请再次输入密码';
      if (password != confirm) {
        return '两次密码输入不一致';
      }
      return null;
    };
  }

  /// 统一社会信用代码校验
  static String? Function() creditCode(TextEditingController controller) {
    return () {
      final value = controller.text.trim();
      if (value.isEmpty) return null;
      if (!RegExp(
        r'^[0-9A-HJ-NPQRTUWXY]{2}\d{6}[0-9A-HJ-NPQRTUWXY]{10}$',
      ).hasMatch(value)) {
        return '请输入正确的统一社会信用代码';
      }
      return null;
    };
  }

  /// 自定义正则校验
  static String? Function() pattern(
    TextEditingController controller,
    RegExp pattern,
    String errorMessage,
  ) {
    return () {
      final value = controller.text.trim();
      if (value.isEmpty) return null;
      if (!pattern.hasMatch(value)) {
        return errorMessage;
      }
      return null;
    };
  }

  /// 长度校验
  static String? Function() length(
    TextEditingController controller, {
    int? min,
    int? max,
    String? fieldName,
  }) {
    return () {
      final value = controller.text;
      if (value.isEmpty) return null;

      if (min != null && value.length < min) {
        return '${fieldName ?? '内容'}长度不能少于$min位';
      }
      if (max != null && value.length > max) {
        return '${fieldName ?? '内容'}长度不能超过$max位';
      }
      return null;
    };
  }

  /// 生成随机密码
  ///
  /// [length] 密码长度，默认12位，范围8-16位
  /// 返回包含大小写字母、数字和特殊字符的随机密码
  static String generatePassword({int length = 12}) {
    // 验证长度参数
    if (length < 8 || length > 16) {
      throw ArgumentError('密码长度必须在8-16位之间，当前传入: $length');
    }

    const lowercase = 'abcdefghijklmnopqrstuvwxyz';
    const uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const numbers = '0123456789';
    const special = '!@#\$%^&*';

    final random = Random.secure();
    String password = '';

    // 确保至少包含每种类型的字符
    password += lowercase[random.nextInt(lowercase.length)];
    password += uppercase[random.nextInt(uppercase.length)];
    password += numbers[random.nextInt(numbers.length)];
    password += special[random.nextInt(special.length)];

    // 填充剩余长度
    const allChars = lowercase + uppercase + numbers + special;
    for (int i = password.length; i < length; i++) {
      password += allChars[random.nextInt(allChars.length)];
    }

    // 打乱顺序
    final chars = password.split('')..shuffle(random);
    return chars.join();
  }
}
