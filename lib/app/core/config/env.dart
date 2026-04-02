/// 环境配置（简化版 - 不使用 envied）
abstract class Env {
  /// API 基础地址
  static const String baseUrl = 'https://api.example.com';

  /// 是否启用日志
  static const bool enableLog = true;

  /// 连接超时时间（毫秒）
  static const int connectTimeout = 30000;

  /// 接收超时时间（毫秒）
  static const int receiveTimeout = 30000;

  /// Token 前缀
  static const String tokenPrefix = 'Bearer';

  /// Authorization 请求头 Key
  static const String authHeaderKey = 'Authorization';

  /// 是否启用双 Token 模式
  static const bool enableDoubleToken = false;
}
