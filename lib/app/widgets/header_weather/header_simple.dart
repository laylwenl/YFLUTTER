import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/weather_icon_util.dart';
import '../../controllers/auth_controller.dart';
import '../../data/repositories/weather_repository.dart';
import '../../core/utils/app_logger.dart';

/// 简单Header组件（不带通知图标）
/// 用于企业侧首页：左侧天气 + 右侧用户头像
class HeaderSimple extends StatefulWidget {

  const HeaderSimple({super.key, this.city, this.username, this.avatarUrl});
  final String? city;
  final String? username;
  final String? avatarUrl;

  @override
  State<HeaderSimple> createState() => _HeaderSimpleState();
}

class _HeaderSimpleState extends State<HeaderSimple> {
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
  /// 蓝色框最大宽度120，padding左右各16，实际文本宽度约88
  /// 按14号字体，大约能显示8-10个字符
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
      height: 150,
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacingLarge,
        AppConstants.spacingLarge,
        AppConstants.spacingLarge,
        AppConstants.spacingLarge,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 左侧：城市和天气（上下布局）
          Expanded(child: _buildWeatherInfo()),

          // 右侧：用户头像和用户名（距离右侧spacingMedium）
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spacingMedium),
            child: _buildUserAvatar(),
          ),
        ],
      ),
    );
  }

  /// 构建天气信息（上下布局）
  Widget _buildWeatherInfo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 上行：城市名称
        Text(
          _city,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppConstants.spacingSmall),
        // 下行：天气图标、温度、天气描述
        Row(
          children: [
            Icon(_weatherIcon, color: _weatherIconColor, size: 24),
            const SizedBox(width: AppConstants.spacingSmall - 2),
            Text(
              _temperature,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(width: AppConstants.spacingSmall - 2),
            Text(
              _weather,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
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
                  vertical: AppConstants.spacingSmall - 2,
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
