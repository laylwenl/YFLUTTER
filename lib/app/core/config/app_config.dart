import 'package:flutter/foundation.dart';

import 'env.dart';

/// 应用运行环境
enum AppEnvironment { dev, staging, prod }

/// 应用配置管理
///
/// 提供多环境切换和功能开关（Feature Flags）支持。
///
/// 示例：
/// ```dart
/// if (AppConfig.instance.featureFlags.enableNewUI) {
///   // 显示新 UI
/// }
/// ```
class AppConfig {
  AppConfig._({required this.environment, required this.featureFlags});

  static AppConfig? _instance;

  /// 获取当前配置实例
  static AppConfig get instance {
    assert(_instance != null, 'AppConfig 未初始化，请先调用 AppConfig.initialize()');
    return _instance!;
  }

  /// 当前运行环境
  final AppEnvironment environment;

  /// 功能开关
  final FeatureFlags featureFlags;

  /// API 基础地址（来自环境变量）
  String get baseUrl => Env.apiBaseUrl;

  /// 是否启用日志
  bool get enableLog => Env.debugLogging;

  /// 是否为开发环境
  bool get isDev => environment == AppEnvironment.dev;

  /// 是否为生产环境
  bool get isProd => environment == AppEnvironment.prod;

  /// 是否为调试模式
  bool get isDebug => kDebugMode;

  /// 初始化应用配置
  static void initialize({required AppEnvironment environment, FeatureFlags? featureFlags}) {
    _instance = AppConfig._(
      environment: environment,
      featureFlags: featureFlags ?? const FeatureFlags(),
    );
  }
}

/// 功能开关配置
///
/// 用于控制功能的启用/禁用，支持灰度发布和 A/B 测试。
class FeatureFlags {
  const FeatureFlags({
    this.enableNewUI = false,
    this.enableAnalytics = false,
    this.enableCrashReporting = true,
    this.enableFConsole = false,
  });

  /// 开发环境默认配置
  factory FeatureFlags.dev() => const FeatureFlags(enableFConsole: true, enableAnalytics: false);

  /// 生产环境默认配置
  factory FeatureFlags.prod() =>
      const FeatureFlags(enableFConsole: false, enableAnalytics: true, enableCrashReporting: true);

  /// 是否启用新版 UI
  final bool enableNewUI;

  /// 是否启用数据分析
  final bool enableAnalytics;

  /// 是否启用崩溃上报
  final bool enableCrashReporting;

  /// 是否启用 FConsole 调试面板
  final bool enableFConsole;
}
