import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/utils/toast_util.dart';
import '../../../core/mixins/form_validation_mixin.dart';

/// 修改密码控制器
class ChangePasswordController extends GetxController with FormValidationMixin {
  final AuthController authController = Get.find<AuthController>();

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final obscureOldPassword = true.obs;
  final obscureNewPassword = true.obs;
  final obscureConfirmPassword = true.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // 使用 FormValidationMixin 添加字段校验
    addFieldValidation(
      'oldPassword',
      oldPasswordController,
      FormValidators.required(
        () => oldPasswordController.text,
        fieldName: '旧密码',
      ),
    );

    addFieldValidation(
      'newPassword',
      newPasswordController,
      FormValidators.password(newPasswordController),
    );

    addFieldValidation(
      'confirmPassword',
      confirmPasswordController,
      FormValidators.confirmPassword(
        newPasswordController,
        confirmPasswordController,
      ),
    );
  }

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

  /// 生成随机密码（默认12位）
  void generatePassword() {
    final password = FormValidators.generatePassword(length: 12);
    newPasswordController.text = password;
    confirmPasswordController.text = password;
    ToastUtil.success('密码已生成');
  }

  /// 复制密码
  void copyPassword() {
    if (newPasswordController.text.isEmpty) {
      ToastUtil.warning('密码为空');
      return;
    }
    Clipboard.setData(ClipboardData(text: newPasswordController.text));
    ToastUtil.success('密码已复制');
  }

  /// 提交修改密码
  Future<void> submit() async {
    // 校验所有字段
    if (!validateAllFields()) {
      ToastUtil.warning('请检查表单填写');
      return;
    }

    final oldPassword = oldPasswordController.text.trim();
    final newPassword = newPasswordController.text.trim();

    // 新旧密码不能相同
    if (oldPassword == newPassword) {
      setFieldError('newPassword', '新密码不能与旧密码相同');
      ToastUtil.warning('新密码不能与旧密码相同');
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

  /// 设置字段错误
  void setFieldError(String fieldName, String error) {
    fieldErrors[fieldName]?.value = error;
  }
}
