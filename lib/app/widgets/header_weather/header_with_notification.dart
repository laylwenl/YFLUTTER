import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/weather_icon_util.dart';
import '../../controllers/auth_controller.dart';
import '../../data/repositories/weather_repository.dart';
import '../../core/utils/app_logger.dart';

/// 带通知图标的Header组件
/// 用于监管侧首页：左侧通知铃铛 + 中间天气 + 右侧用户头像
class HeaderWithNotification extends StatefulWidget {

  const HeaderWithNotification({
    super.key,
    this.notificationCount = 0,
    this.onNotificationTap,
    this.city,
    this.username,
    this.avatarUrl,
  });
  final int notificationCount;
  final VoidCallback? onNotificationTap;
  final String? city;
  final String? username;
  final String? avatarUrl;

  @override
  State<HeaderWithNotification> createState() => _HeaderWithNotificationState();
}

class _HeaderWithNotificationState extends State<HeaderWithNotification> {
  final WeatherRepository _weatherRepository = WeatherRepository();
  final AuthController _authController = Get.find<AuthController>();

  late String _city;
  late String _username;
  late String? _avatarUrl;
  String _temperature = '-';
  String _weather = '-';
  late IconData _weatherIcon;
  late Color _weatherIconColor;

  @override
  void initState() {
    super.initState();
    _city = widget.city ?? '银川';
    final rawUsername =
        widget.username ??
        _authController.currentUser.value?.username ??
        'admin';
    _username = _truncateUsername(rawUsername);
    _avatarUrl = widget.avatarUrl ?? _authController.currentUser.value?.avatar;
    _weatherIcon = Icons.wb_sunny;
    _weatherIconColor = const Color(0xFFFDB813);
    _fetchWeather();
  }

  /// 截断用户名，最多显示到蓝色框最大宽度能容纳的字数
  /// 蓝色框最大宽度140，padding左右各16，实际文本宽度约108
  /// 按14号字体，大约能显示10-12个字符
  String _truncateUsername(String username) {
    if (username.length > 15) {
      return '${username.substring(0, 15)}...';
    }
    return username;
  }

  Future<void> _fetchWeather() async {
    try {
      final weather = await _weatherRepository.getCurrentWeather(
        location: _city,
      );
      if (mounted) {
        setState(() {
          _temperature = '${weather.temperature}°C';
          _weather = weather.condition;
          _weatherIcon = WeatherIconUtil.getWeatherIcon(weather.conditionCode);
          _weatherIconColor = WeatherIconUtil.getWeatherIconColor(
            weather.conditionCode,
          );
        });
      }
    } catch (e, stackTrace) {
      AppLogger.e('获取天气信息失败: $e', error: e, stackTrace: stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.fromLTRB(
        0,
        AppConstants.spacingLarge,
        0,
        AppConstants.spacingLarge,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 左侧：通知铃铛（距离左侧spacingMedium）
          Padding(
            padding: const EdgeInsets.only(left: AppConstants.spacingMedium),
            child: _buildNotificationIcon(),
          ),

          // 中间：城市和天气（上下布局）
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingLarge,
              ),
              child: _buildWeatherInfo(),
            ),
          ),

          // 右侧：用户头像和用户名（距离右侧spacingMedium）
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
        onTap: widget.onNotificationTap,
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.notifications_outlined,
              color: Colors.white,
              size: 32,
            ),
            if (widget.notificationCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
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
                    '${widget.notificationCount}',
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

  /// 构建天气信息（上下布局）
  Widget _buildWeatherInfo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 上行：城市名称
        Text(
          _city,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppConstants.spacingSmall),
        // 下行：天气图标、温度、天气描述
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_weatherIcon, color: _weatherIconColor, size: 20),
            const SizedBox(width: AppConstants.spacingSmall - 2),
            Text(
              _temperature,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(width: AppConstants.spacingSmall - 2),
            Text(
              _weather,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 构建用户头像
  Widget _buildUserAvatar() {
    return SizedBox(
      width: 140,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 头像（顶部）
          Positioned(
            top: 0,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
              child: _avatarUrl != null
                  ? ClipOval(
                      child: Image.network(
                        _avatarUrl!,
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
          // 用户名标签（覆盖头像下三分之一）
          Positioned(
            bottom: 0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingLarge,
                  vertical: AppConstants.spacingXSmall,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6),
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: Text(
                  _username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
