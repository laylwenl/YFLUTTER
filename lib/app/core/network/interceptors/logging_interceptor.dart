import 'package:dio/dio.dart';

import '../../services/logger_service.dart';

/// 日志拦截器
///
/// 记录所有网络请求和响应（仅开发环境）
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger);

  final LoggerService _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug('[HTTP] --> ${options.method} ${options.uri}', options.data);
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _logger.debug(
      '[HTTP] <-- ${response.statusCode} ${response.requestOptions.uri}',
      response.data,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning('[HTTP] ERROR ${err.requestOptions.uri}: ${err.message}', err.response?.data);
    handler.next(err);
  }
}
