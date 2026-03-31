import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:food_app/app/core/constants/app_constants.dart';
import 'package:get/get.dart';

import '../../../widgets/index.dart';
import '../controllers/me_controller.dart';
import '../widgets/qr_modal.dart';
import '../widgets/version_modal.dart';

/// 我的页面 - 与 food-sentry-app 设计一致
class MeView extends GetView<MeController> {
  const MeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: const CommonAppBar(title: '我的', showLeading: false),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(12.w),
            child: Column(
              children: [
                _buildProfileCard(),
                SizedBox(height: 12.h),
                _buildMenuList(),
              ],
            ),
          ),
          // 软件版本弹窗
          Obx(
            () => controller.showUpdateModal.value && controller.updateInfo.value != null
                ? VersionModal(
                    versionInfo: controller.updateInfo.value!,
                    onClose: () => controller.showUpdateModal.value = false,
                  )
                : const SizedBox.shrink(),
          ),
          // APP 二维码弹窗
          Obx(
            () => controller.showQrModal.value && controller.qrUrl.value.isNotEmpty
                ? QrModal(
                    qrUrl: controller.qrUrl.value,
                    onClose: () => controller.showQrModal.value = false,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  /// 底部导航栏
  Widget _buildBottomNav() {
    return Obx(
      () => CommonBottomNav(
        currentIndex: controller.currentTabIndex.value,
        onTap: controller.changeTab,
      ),
    );
  }

  /// 个人信息卡片
  Widget _buildProfileCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 顶部背景
          Container(
            height: 80.h,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F0FE),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.r),
                topRight: Radius.circular(12.r),
              ),
            ),
          ),
          // 头像和用户信息
          Transform.translate(
            offset: Offset(0, -40.h),
            child: Column(
              children: [
                Obx(() {
                  final user = controller.authController.currentUser.value;
                  return Container(
                    width: 90.w,
                    height: 90.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3.w),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: user?.avatar != null && user!.avatar.isNotEmpty
                          ? Image.network(
                              user.avatar,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _buildDefaultAvatar(),
                            )
                          : _buildDefaultAvatar(),
                    ),
                  );
                }),
                SizedBox(height: 12.h),
                Obx(() {
                  final user = controller.authController.currentUser.value;
                  return Text(
                    user?.username ?? '未登录用户',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1a1a1a),
                    ),
                  );
                }),
                SizedBox(height: 6.h),
                Obx(() {
                  final user = controller.authController.currentUser.value;
                  return Text(
                    user?.nickname ?? '',
                    style: TextStyle(fontSize: 12.sp, color: const Color(0xFF999999)),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 默认头像
  Widget _buildDefaultAvatar() {
    return Container(
      color: const Color(0xFFE5E7EB),
      child: Icon(Icons.person, size: 45.sp, color: const Color(0xFF9CA3AF)),
    );
  }

  /// 菜单列表
  Widget _buildMenuList() {
    return Column(
      children: [
        // 关怀模式
        _buildMenuItem(
          icon: Icons.visibility_outlined,
          title: '关怀模式',
          showArrow: false,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 自定义按钮（仅在关怀模式开启时显示）
              Obx(() {
                if (!controller.careMode) return const SizedBox.shrink();
                return GestureDetector(
                  onTap: controller.showFontSizeDialog,
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppConstants.spacingXSmall),
                    child: Text(
                      '自定义字体大小?',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: const Color(0xFF3b82f6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
              // 关怀模式开关
              Obx(
                () => Transform.scale(
                  scale: 0.7,
                  child: Switch(
                    value: controller.careMode,
                    onChanged: controller.setCareMode,
                    activeThumbColor: const Color(0xFF3b82f6),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        // 修改密码
        _buildMenuItem(
          icon: Icons.lock_outline,
          title: '修改密码',
          onTap: controller.goToChangePassword,
        ),
        SizedBox(height: 6.h),
        // 软件版本
        _buildMenuItem(icon: Icons.info_outline, title: '软件版本', onTap: controller.checkVersion),
        SizedBox(height: 6.h),
        // 企业二维码
        _buildMenuItem(
          icon: Icons.qr_code_outlined,
          title: '企业二维码',
          onTap: controller.showEnterpriseQr,
        ),
        SizedBox(height: 6.h),
        // APP 二维码
        _buildMenuItem(icon: Icons.favorite_outline, title: 'APP 二维码', onTap: controller.showAppQr),
        SizedBox(height: 6.h),
        // 退出登录
        _buildMenuItem(icon: Icons.logout, title: '退出登录', onTap: controller.logout),
      ],
    );
  }

  /// 菜单项
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    bool showArrow = true,
    Widget? trailing,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // 图标
            Container(
              width: 28.w,
              height: 28.w,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF0F2F5)),
              child: Icon(icon, size: 16.sp, color: const Color(0xFFAFB6C5)),
            ),
            SizedBox(width: 10.w),
            // 标题
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 15.sp, color: const Color(0xFF666666)),
              ),
            ),
            // 右侧内容
            if (trailing != null)
              trailing
            else if (showArrow)
              Icon(Icons.arrow_forward_ios, size: 14.sp, color: const Color(0xFFD3DAE8)),
          ],
        ),
      ),
    );
  }

  /// 字体大小滑块
}
