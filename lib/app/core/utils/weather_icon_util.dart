import 'package:flutter/material.dart';

/// 天气代码到Flutter IconData的映射
class WeatherIconUtil {
  static const Map<int, IconData> weatherCodeToIcon = {
    // 晴天
    0: Icons.wb_sunny,
    1: Icons.wb_sunny,
    // 多云
    4: Icons.wb_cloudy,
    5: Icons.wb_cloudy,
    6: Icons.wb_cloudy,
    7: Icons.wb_cloudy,
    8: Icons.wb_cloudy,
    // 阴天
    9: Icons.cloud,
    // 雨天
    10: Icons.grain,
    11: Icons.flash_on,
    12: Icons.flash_on,
    13: Icons.grain,
    14: Icons.grain,
    15: Icons.grain,
    16: Icons.grain,
    17: Icons.grain,
    18: Icons.grain,
    19: Icons.grain,
    // 雪天
    20: Icons.ac_unit,
    21: Icons.ac_unit,
    22: Icons.ac_unit,
    23: Icons.ac_unit,
    24: Icons.ac_unit,
    25: Icons.ac_unit,
    // 雾霾沙尘
    26: Icons.cloud,
    27: Icons.cloud,
    28: Icons.cloud,
    29: Icons.cloud,
    30: Icons.cloud,
    31: Icons.cloud,
    32: Icons.cloud,
    33: Icons.cloud,
    34: Icons.cloud,
    35: Icons.cloud,
    36: Icons.cloud,
    37: Icons.cloud,
    38: Icons.cloud,
    // 其他
    99: Icons.wb_sunny,
  };

  /// 根据天气代码获取图标
  static IconData getWeatherIcon(String code) {
    try {
      final codeNum = int.parse(code);
      return weatherCodeToIcon[codeNum] ?? Icons.wb_sunny;
    } catch (e) {
      return Icons.wb_sunny;
    }
  }

  /// 根据天气代码获取图标颜色
  static Color getWeatherIconColor(String code) {
    try {
      final codeNum = int.parse(code);
      // 雨天和雪天用蓝色，其他用黄色
      if ((codeNum >= 10 && codeNum <= 25) ||
          (codeNum >= 26 && codeNum <= 38)) {
        return const Color(0xFF60A5FA);
      }
      return const Color(0xFFFDB813);
    } catch (e) {
      return const Color(0xFFFDB813);
    }
  }
}
