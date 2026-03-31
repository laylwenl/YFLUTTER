import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/auth_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/toast_util.dart';
import '../../../routes/app_pages.dart';

/// 登录控制器
class LoginController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  // 表单控制器
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  // 响应式状态
  final isLoading = false.obs;
  final obscurePassword = true.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedCredentials();
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  /// 加载保存的账号密码
  Future<void> _loadSavedCredentials() async {
    // 设置默认账号密码
    // usernameController.text = 'admin';
    // passwordController.text = 'admin123';
    // usernameController.text = 'ltAdmin';
    // passwordController.text = 'bHH08k8l-EZ8';
    // usernameController.text = 'scAdmin';
    // passwordController.text = '5*056Wu]AMGk';
    // usernameController.text = 'cyadmin';
    // passwordController.text = '^kmPPtE#v)0k';
    usernameController.text = 'CY20260226002';
    passwordController.text = '13156258989';
  }

  /// 切换密码可见性
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// 验证表单
  bool _validateForm() {
    // 验证用户名
    if (usernameController.text.trim().isEmpty) {
      ToastUtil.warning('请输入账号');
      return false;
    }

    // 验证密码
    if (passwordController.text.isEmpty) {
      ToastUtil.warning('请输入密码');
      return false;
    }

    return true;
  }

  /// 执行登录
  Future<void> login() async {
    if (!_validateForm()) return;

    isLoading.value = true;

    try {
      final success = await authController.login(
        username: usernameController.text.trim(),
        password: passwordController.text,
      );

      if (success) {
        isLoading.value = false;

        // 显示提示
        ToastUtil.success('登录成功');

        // 根据用户角色跳转到对应的首页
        final homeRoute = authController.homeRoute;

        // 使用 offAllNamed 清除所有路由栈，防止返回到登录页
        Get.offAllNamed(homeRoute);
      } else {
        isLoading.value = false;
      }
    } catch (e) {
      isLoading.value = false;
      rethrow;
    }
  }

  /// 跳转到注册页
  void goToRegister() {
    Get.toNamed(AppConstants.routeRegister);
  }

  /// 跳转到用户协议
  void goToUserAgreement() {
    Get.toNamed(Routes.USER_AGREEMENT);
  }

  /// 跳转到隐私政策
  void goToPrivacyPolicy() {
    Get.toNamed(Routes.PRIVACY_POLICY);
  }

  /// 忘记密码
  void forgotPassword() {
    ToastUtil.info('请联系管理员重置密码');
  }
}
