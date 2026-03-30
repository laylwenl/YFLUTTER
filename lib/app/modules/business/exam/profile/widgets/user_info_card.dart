import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../controllers/auth_controller.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/utils/avatar_util.dart';

/// 用户信息卡片组件
class UserInfoCard extends StatelessWidget {
  const UserInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final user = authController.currentUser.value;
      final enterprise = authController.enterprise.value;
      final avatarUrl = AvatarUtil.resolveAvatar(user?.avatar);

      return Container(
        padding: const EdgeInsets.all(AppConstants.radiusMedium),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // 头像
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E7EB), width: 2),
              ),
              child: ClipOval(
                child: avatarUrl != null
                    ? Image.network(
                        avatarUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _buildDefaultAvatar(),
                      )
                    : _buildDefaultAvatar(),
              ),
            ),
            const SizedBox(width: AppConstants.spacingLarge),
            // 用户信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.username ?? '未登录用户',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingXSmall),
                  Text(
                    enterprise?.name ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: const Color(0xFFE5E7EB),
      child: const Icon(Icons.person, size: 30, color: Color(0xFF9CA3AF)),
    );
  }
}
