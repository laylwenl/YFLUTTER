/// 环境配置
class EnvConfig {
  // 当前环境
  static const String ENV = String.fromEnvironment('ENV', defaultValue: 'dev');

  // 基础URL配置
  static String get baseUrl {
    switch (ENV) {
      case 'prod':
        return 'http://1.14.105.247:8080/api';
      case 'staging':
        return 'http://192.168.2.14:8080/api';
      default:
        return 'http://192.168.2.14:8080/api'; // 开发环境，与 food-sentry-app 一致
    }
  }

  // 是否启用日志
  static bool get enableLog => ENV != 'prod';

  // 请求超时时间（毫秒）
  static const int connectTimeout = 60000;
  static const int receiveTimeout = 60000;

  // Token配置
  static const String tokenPrefix = 'JW'; // 后端要求使用 JW 前缀
  static const String authHeaderKey = 'Authorization';

  // 是否启用双Token模式
  static const bool enableDoubleToken = false;
}
