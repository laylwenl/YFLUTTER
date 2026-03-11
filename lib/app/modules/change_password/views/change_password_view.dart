import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../widgets/index.dart';
import '../controllers/change_password_controller.dart';

/// 修改密码页面
class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppBar(title: '修改密码'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(30.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              _buildForm(),
              SizedBox(height: 40.h),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      children: [
        Obx(
          () => _buildPasswordField(
            controller: controller.oldPasswordController,
            hintText: '请输入旧密码',
            obscureText: controller.obscureOldPassword.value,
            onToggleVisibility: controller.toggleOldPasswordVisibility,
          ),
        ),
        SizedBox(height: 20.h),
        Obx(
          () => _buildPasswordField(
            controller: controller.newPasswordController,
            hintText: '请输入新密码（至少6位）',
            obscureText: controller.obscureNewPassword.value,
            onToggleVisibility: controller.toggleNewPasswordVisibility,
          ),
        ),
        SizedBox(height: 20.h),
        Obx(
          () => _buildPasswordField(
            controller: controller.confirmPasswordController,
            hintText: '请再次输入新密码',
            obscureText: controller.obscureConfirmPassword.value,
            onToggleVisibility: controller.toggleConfirmPasswordVisibility,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FF),
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(fontSize: 14.sp, color: const Color(0xFF999999)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 14.h,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              obscureText ? Icons.visibility_off : Icons.visibility,
              color: const Color(0xFF999999),
              size: 20.sp,
            ),
            onPressed: onToggleVisibility,
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: 44.h,
        child: BrnBigMainButton(
          title: controller.isLoading.value ? '提交中...' : '确认修改',
          isEnable: !controller.isLoading.value,
          onTap: controller.submit,
        ),
      ),
    );
  }
}
