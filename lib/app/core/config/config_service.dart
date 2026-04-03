import 'package:injectable/injectable.dart';
import 'env.dart';

/// 全局配置中心
@lazySingleton
class ConfigService {
  /// 是否为调试模式
  bool get isDebug => Env.debugLogging;

  /// 基础接口地址
  String get apiBaseUrl => Env.apiBaseUrl;

  /// 其他运行时配置...
}
