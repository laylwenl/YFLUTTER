/// 本地存储 Key 常量
///
/// 统一管理所有 SharedPreferences 的 key，避免硬编码
abstract class StorageKeys {
  // ─── 认证 ─────────────────────────────────────────────────────────────────
  static const token = 'auth_token';
  static const refreshToken = 'auth_refresh_token';
  static const tokenExpiry = 'auth_token_expiry';
  static const userId = 'auth_user_id';

  // ─── 用户信息 ─────────────────────────────────────────────────────────────
  static const userInfo = 'user_info';

  // ─── 主题 ─────────────────────────────────────────────────────────────────
  static const isDarkMode = 'theme_is_dark_mode';
  static const themeColor = 'theme_color';

  // ─── 语言 ─────────────────────────────────────────────────────────────────
  static const locale = 'locale';

  // ─── 应用 ─────────────────────────────────────────────────────────────────
  static const isFirstLaunch = 'app_is_first_launch';
  static const lastVersion = 'app_last_version';
}
