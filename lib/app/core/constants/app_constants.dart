/// 应用全局常量
abstract class AppConstants {
  /// 应用名称
  static const appName = 'Flutter Base Architecture';

  /// 分页默认每页数量
  static const defaultPageSize = 20;

  /// 网络请求超时（秒）
  static const connectTimeout = 30;
  static const receiveTimeout = 30;

  /// 图片最大上传大小（MB）
  static const maxImageSizeMB = 10;

  /// Token 刷新提前时间（分钟）
  static const tokenRefreshAheadMinutes = 5;

  /// 动画时长
  static const animationDurationMs = 300;
  static const animationDuration = Duration(milliseconds: animationDurationMs);

  // ─── UI 间距 ─────────────────────────────────────────────────────────────
  static const double spacingXSmall = 4.0;
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  static const double spacingXLarge = 32.0;

  // ─── UI 圆角 ─────────────────────────────────────────────────────────────
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
}
