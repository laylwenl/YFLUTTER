import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../controllers/register_controller.dart';

/// 注册页面 - 与 food-sentry-app 设计一致
class RegisterView extends GetView<RegisterController> {
  const RegisterView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 60.h),
                _buildTitle(),
                SizedBox(height: 30.h),
                _buildForm(),
                SizedBox(height: 20.h),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 标题区域
  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '欢迎注册',
          style: TextStyle(
            fontSize: 26.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1a1a1a),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          '食品安全监管管理APP',
          style: TextStyle(
            fontSize: 16.sp,
            color: const Color(0xFF999999),
          ),
        ),
      ],
    );
  }

  /// 表单区域
  Widget _buildForm() {
    return Column(
      children: [
        // 企业选择
        Obx(() => _buildEnterpriseSelector()),
        SizedBox(height: 18.h),
        // 角色选择
        Obx(() => _buildRoleSelector()),
        SizedBox(height: 18.h),
        // 手机号输入
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FF),
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: TextField(
            controller: controller.phoneController,
            keyboardType: TextInputType.number,
            maxLength: 11,
            decoration: InputDecoration(
              hintText: '请输入手机号',
              hintStyle: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF999999),
              ),
              border: InputBorder.none,
              counterText: '',
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 14.h,
              ),
            ),
          ),
        ),
        SizedBox(height: 18.h),
        // 密码输入
        Obx(() => Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FF),
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: TextField(
                controller: controller.passwordController,
                obscureText: controller.obscurePassword.value,
                decoration: InputDecoration(
                  hintText: '密码（8-50位，含大小写字母和数字）',
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xFF999999),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 14.h,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.obscurePassword.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color(0xFF999999),
                      size: 20.sp,
                    ),
                    onPressed: controller.togglePasswordVisibility,
                  ),
                ),
              ),
            )),
        SizedBox(height: 18.h),
        // 确认密码输入
        Obx(() => Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FF),
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: TextField(
                controller: controller.confirmPasswordController,
                obscureText: controller.obscureConfirmPassword.value,
                decoration: InputDecoration(
                  hintText: '请再次输入密码',
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xFF999999),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 14.h,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.obscureConfirmPassword.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color(0xFF999999),
                      size: 20.sp,
                    ),
                    onPressed: controller.toggleConfirmPasswordVisibility,
                  ),
                ),
              ),
            )),
        SizedBox(height: 34.h),
        // 注册按钮
        Obx(() => SizedBox(
              width: double.infinity,
              height: 44.h,
              child: BrnBigMainButton(
                title: controller.isLoading.value ? '注册中...' : '注册',
                isEnable: !controller.isLoading.value,
                onTap: controller.register,
              ),
            )),
      ],
    );
  }

  /// 企业选择器
  Widget _buildEnterpriseSelector() {
    return GestureDetector(
      onTap: controller.showEnterpriseSelector,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FF),
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                controller.selectedEnterprise.value?.name ?? '请搜索选择企业',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: controller.selectedEnterprise.value != null
                      ? const Color(0xFF333333)
                      : const Color(0xFF999999),
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: const Color(0xFF999999),
            ),
          ],
        ),
      ),
    );
  }

  /// 角色选择器
  Widget _buildRoleSelector() {
    return GestureDetector(
      onTap: controller.showRoleSelector,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FF),
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                controller.selectedRole.value?.roleName ?? '请选择角色',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: controller.selectedRole.value != null
                      ? const Color(0xFF333333)
                      : const Color(0xFF999999),
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.sp,
              color: const Color(0xFF999999),
            ),
          ],
        ),
      ),
    );
  }

  /// 底部区域
  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '已有账号？',
          style: TextStyle(
            fontSize: 11.sp,
            color: const Color(0xFF999999),
          ),
        ),
        GestureDetector(
          onTap: controller.goToLogin,
          child: Text(
            '立即登录',
            style: TextStyle(
              fontSize: 11.sp,
              color: const Color(0xFF3b82f6),
            ),
          ),
        ),
      ],
    );
  }
}
