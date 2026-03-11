import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../core/config/env_config.dart';

/// 日志拦截器
class LoggingInterceptor extends Interceptor {
  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 75,
      colors: true,
      printEmojis: true,
    ),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (EnvConfig.enableLog) {
      _logger.i(
        '┌─────────────────────────────────────────────────────────────\n'
        '│ 请求: ${options.method} ${options.uri}\n'
        '│ Headers: ${options.headers}\n'
        '│ Data: ${options.data}\n'
        '└─────────────────────────────────────────────────────────────',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (EnvConfig.enableLog) {
      _logger.i(
        '┌─────────────────────────────────────────────────────────────\n'
        '│ 响应: ${response.statusCode} ${response.requestOptions.uri}\n'
        '│ Data: ${response.data}\n'
        '└─────────────────────────────────────────────────────────────',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (EnvConfig.enableLog) {
      _logger.e(
        '┌─────────────────────────────────────────────────────────────\n'
        '│ 错误: ${err.requestOptions.method} ${err.requestOptions.uri}\n'
        '│ Message: ${err.message}\n'
        '│ Response: ${err.response?.data}\n'
        '└─────────────────────────────────────────────────────────────',
      );
    }
    handler.next(err);
  }
}
