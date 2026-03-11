import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';

/// 登录页面 - 与 food-sentry-app 设计一致
class LoginView extends GetView<LoginController> {
  const LoginView({Key? key}) : super(key: key);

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
          '您好！',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1a1a1a),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          '欢迎登录',
          style: TextStyle(
            fontSize: 24.sp,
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
        // 账号输入框
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FF),
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: TextField(
            controller: controller.usernameController,
            decoration: InputDecoration(
              hintText: '请输入账号',
              hintStyle: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF999999),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 14.h,
              ),
            ),
          ),
        ),
        SizedBox(height: 18.h),
        // 密码输入框
        Obx(() => Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FF),
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: TextField(
                controller: controller.passwordController,
                obscureText: controller.obscurePassword.value,
                decoration: InputDecoration(
                  hintText: '请输入密码',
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
        SizedBox(height: 34.h),
        // 登录按钮
        Obx(() => SizedBox(
              width: double.infinity,
              height: 44.h,
              child: BrnBigMainButton(
                title: controller.isLoading.value ? '登录中...' : '登录',
                isEnable: !controller.isLoading.value,
                onTap: controller.login,
              ),
            )),
      ],
    );
  }

  /// 底部区域
  Widget _buildFooter() {
    return Column(
      children: [
        // 注册链接
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text(
                '没有账号？',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF999999),
                ),
              ),
              GestureDetector(
                onTap: controller.goToRegister,
                child: Text(
                  '立即注册',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xFF3b82f6),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        // 协议
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text(
                '登录即代表同意',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF999999),
                ),
              ),
              GestureDetector(
                onTap: controller.goToUserAgreement,
                child: Text(
                  '《用户协议》',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF3b82f6),
                  ),
                ),
              ),
              GestureDetector(
                onTap: controller.goToPrivacyPolicy,
                child: Text(
                  '《隐私协议》',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF3b82f6),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
