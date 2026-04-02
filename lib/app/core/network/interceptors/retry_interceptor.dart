import 'package:dio/dio.dart';

/// 重试拦截器
///
/// 网络超时或服务器 5xx 错误时自动重试
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 1),
  });

  final Dio dio;
  final int maxRetries;
  final Duration retryDelay;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (!_shouldRetry(err)) {
      return handler.next(err);
    }

    final retryCount = (err.requestOptions.extra['retryCount'] as int?) ?? 0;

    if (retryCount >= maxRetries) {
      return handler.next(err);
    }

    err.requestOptions.extra['retryCount'] = retryCount + 1;

    // 指数退避：1s, 2s, 3s
    await Future<void>.delayed(retryDelay * (retryCount + 1));

    try {
      final response = await dio.fetch<dynamic>(err.requestOptions);
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.next(e);
    }
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.response?.statusCode ?? 0) >= 500;
  }
}
