import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// 设备信息工具类
abstract class DeviceUtils {
  /// 是否是 iOS
  static bool get isIOS => !kIsWeb && Platform.isIOS;

  /// 是否是 Android
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// 是否是 Web
  static bool get isWeb => kIsWeb;

  /// 是否是桌面端
  static bool get isDesktop =>
      !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

  /// 是否是移动端
  static bool get isMobile => isIOS || isAndroid;

  /// 是否是调试模式
  static bool get isDebug => kDebugMode;

  /// 是否是发布模式
  static bool get isRelease => kReleaseMode;

  /// 获取屏幕尺寸
  static Size screenSize(BuildContext context) => MediaQuery.sizeOf(context);

  /// 获取屏幕宽度
  static double screenWidth(BuildContext context) => MediaQuery.sizeOf(context).width;

  /// 获取屏幕高度
  static double screenHeight(BuildContext context) => MediaQuery.sizeOf(context).height;

  /// 是否是平板（宽度 > 600）
  static bool isTablet(BuildContext context) => MediaQuery.sizeOf(context).width > 600;

  /// 获取应用信息
  static Future<PackageInfo> getPackageInfo() => PackageInfo.fromPlatform();

  /// 获取应用版本号
  static Future<String> getVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  /// 获取应用构建号
  static Future<String> getBuildNumber() async {
    final info = await PackageInfo.fromPlatform();
    return info.buildNumber;
  }
}
