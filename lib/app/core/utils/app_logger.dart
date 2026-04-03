import 'package:talker_flutter/talker_flutter.dart';
import '../di/injection.dart';

/// 应用日志工具类 (迁移至 Talker 引擎)
class AppLogger {
  AppLogger._();

  static final Talker _talker = getIt<Talker>();

  /// Debug 日志
  static void d(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _talker.debug(message, error, stackTrace);
  }

  /// Info 日志
  static void i(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _talker.info(message, error, stackTrace);
  }

  /// Warning 日志
  static void w(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _talker.warning(message, error, stackTrace);
  }

  /// Error 日志
  static void e(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _talker.error(message, error, stackTrace);
  }

  /// Fatal 日志 (Critical)
  static void f(dynamic message, {dynamic error, StackTrace? stackTrace}) {
    _talker.critical(message, error, stackTrace);
  }
}
