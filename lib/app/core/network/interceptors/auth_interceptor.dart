import 'package:dio/dio.dart';

/// 认证拦截器
///
/// 自动为每个请求添加 Authorization Header
/// Token 由 DioClient.setToken() 统一管理
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Token 已在 DioClient.setToken() 中设置到 defaultHeaders
    // 此处可添加其他通用请求头
    options.headers['X-Platform'] = 'flutter';
    handler.next(options);
  }
}
