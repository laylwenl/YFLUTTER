import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// 日志服务
///
/// 基于 Talker 封装，提供分级日志和全局错误捕获
///
/// 示例：
/// ```dart
/// final logger = inject<LoggerService>();
/// logger.info('用户登录成功');
/// logger.error('网络请求失败', error, stackTrace);
/// ```
@lazySingleton
class LoggerService {
  late final Talker _talker;

  Talker get talker => _talker;

  /// 初始化日志服务
  Future<void> init() async {
    _talker = TalkerFlutter.init(
      settings: TalkerSettings(enabled: true, useConsoleLogs: kDebugMode),
    );

    // 全局捕获 Flutter 框架错误
    FlutterError.onError = (details) {
      _talker.handle(details.exception, details.stack, 'Flutter Error');
    };

    // 全局捕获 Dart 异步错误
    PlatformDispatcher.instance.onError = (error, stack) {
      _talker.handle(error, stack, 'Dart Error');
      return true;
    };
  }

  void verbose(String message, [Object? data]) => _talker.verbose(message, data);

  void debug(String message, [Object? data]) => _talker.debug(message, data);

  void info(String message, [Object? data]) => _talker.info(message, data);

  void warning(String message, [Object? data]) => _talker.warning(message, data);

  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      _talker.error(message, error, stackTrace);

  void critical(String message, [Object? error, StackTrace? stackTrace]) =>
      _talker.critical(message, error, stackTrace);

  /// 记录任意异常（自动判断级别）
  void handle(Object error, [StackTrace? stackTrace, String? msg]) =>
      _talker.handle(error, stackTrace, msg);
}
