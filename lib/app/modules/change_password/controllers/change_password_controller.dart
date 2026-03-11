import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/utils/toast_util.dart';

/// 修改密码控制器
class ChangePasswordController extends GetxController {
  final AuthController authController = Get.find<AuthController>();

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final obscureOldPassword = true.obs;
  final obscureNewPassword = true.obs;
  final obscureConfirmPassword = true.obs;
  final isLoading = false.obs;

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  /// 切换旧密码可见性
  void toggleOldPasswordVisibility() {
    obscureOldPassword.value = !obscureOldPassword.value;
  }

  /// 切换新密码可见性
  void toggleNewPasswordVisibility() {
    obscureNewPassword.value = !obscureNewPassword.value;
  }

  /// 切换确认密码可见性
  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  /// 提交修改密码
  Future<void> submit() async {
    final oldPassword = oldPasswordController.text.trim();
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (oldPassword.isEmpty) {
      ToastUtil.error('请输入旧密码');
      return;
    }

    if (newPassword.isEmpty) {
      ToastUtil.error('请输入新密码');
      return;
    }

    if (newPassword.length < 6) {
      ToastUtil.error('新密码长度不能少于6位');
      return;
    }

    if (confirmPassword.isEmpty) {
      ToastUtil.error('请确认新密码');
      return;
    }

    if (newPassword != confirmPassword) {
      ToastUtil.error('两次输入的密码不一致');
      return;
    }

    if (oldPassword == newPassword) {
      ToastUtil.error('新密码不能与旧密码相同');
      return;
    }

    isLoading.value = true;
    final success = await authController.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
    isLoading.value = false;

    if (success) {
      Get.back();
    }
  }
}
