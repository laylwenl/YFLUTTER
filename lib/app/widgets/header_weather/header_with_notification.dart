import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// 带通知图标的Header组件
/// 用于监管侧首页：左侧通知铃铛 + 中间天气 + 右侧用户头像
class HeaderWithNotification extends StatelessWidget {
  final int notificationCount;
  final VoidCallback? onNotificationTap;
  final String city;
  final String temperature;
  final String weather;
  final IconData weatherIcon;
  final Color weatherIconColor;
  final String username;
  final String? avatarUrl;

  const HeaderWithNotification({
    super.key,
    this.notificationCount = 0,
    this.onNotificationTap,
    this.city = '银川',
    this.temperature = '2°C',
    this.weather = '晴',
    this.weatherIcon = Icons.wb_sunny,
    this.weatherIconColor = const Color(0xFFFDB813),
    this.username = 'admin',
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: EdgeInsets.fromLTRB(
        AppConstants.spacingLarge + 4,
        AppConstants.spacingLarge,
        AppConstants.spacingLarge + 4,
        AppConstants.spacingLarge,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 左侧：通知铃铛
          _buildNotificationIcon(),
          
          // 中间：城市和天气
          Expanded(
            child: _buildWeatherInfo(),
          ),
          
          // 右侧：用户头像和用户名
          _buildUserAvatar(),
        ],
      ),
    );
  }

  /// 构建通知图标
  Widget _buildNotificationIcon() {
    return SizedBox(
      width: 48,
      height: 48,
      child: InkWell(
        onTap: onNotificationTap,
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.notifications_outlined,
              color: Colors.white,
              size: 32,
            ),
            if (notificationCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingXSmall + 1,
                    vertical: AppConstants.spacingXSmall / 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4757),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Text(
                    '$notificationCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      height: 1.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 构建天气信息
  Widget _buildWeatherInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          city,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(width: AppConstants.spacingMedium),
        Icon(
          weatherIcon,
          color: weatherIconColor,
          size: 24,
        ),
        SizedBox(width: AppConstants.spacingSmall - 2),
        Text(
          temperature,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(width: AppConstants.spacingSmall - 2),
        Text(
          weather,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  /// 构建用户头像
  Widget _buildUserAvatar() {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 头像
          Positioned(
            top: 0,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
              child: avatarUrl != null
                  ? ClipOval(
                      child: Image.network(
                        avatarUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.person,
                            color: Color(0xFF9CA3AF),
                            size: 32,
                          );
                        },
                      ),
                    )
                  : const Icon(
                      Icons.person,
                      color: Color(0xFF9CA3AF),
                      size: 32,
                    ),
            ),
          ),
          // 用户名标签（覆盖在头像底部）
          Positioned(
            bottom: 0,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppConstants.spacingLarge,
                vertical: AppConstants.spacingSmall - 2,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6),
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
              child: Text(
                username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
