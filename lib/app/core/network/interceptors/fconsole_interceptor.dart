import 'package:dio/dio.dart';
import 'package:fconsole/fconsole.dart';

/// FConsole 网络请求拦截器
/// 使用 FlowLog 记录每一次网络请求，支持 JSON 树状展示
class FConsoleInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final logger = _getLogger(options);
    logger.log('🚀 开始请求 ${options.method}');
    logger.log('📍 URL: ${options.uri}');

    if (options.data != null) {
      logger.log('📦 Request Data:');
      logger.log(options.data);
    }

    if (options.queryParameters.isNotEmpty) {
      logger.log('🔍 Query Parameters:');
      logger.log(options.queryParameters);
    }

    if (options.headers.isNotEmpty) {
      logger.log('📋 Headers:');
      logger.log(options.headers);
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final logger = _getLogger(response.requestOptions);
    logger.log('✅ 请求成功');
    logger.log('📊 Status Code: ${response.statusCode}');
    logger.log('📥 Response Data:');
    logger.log(response.data);
    logger.end('请求完成');

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final logger = _getLogger(err.requestOptions);
    logger.error('❌ 请求失败: ${err.message}');

    if (err.response != null) {
      logger.error('📊 Status Code: ${err.response?.statusCode}');
      logger.error('📥 Error Response:');
      logger.error(err.response?.data);
    }

    logger.end('请求错误结束');

    handler.next(err);
  }

  /// 获取 FlowLog 实例
  FlowLog _getLogger(RequestOptions options) {
    return FlowLog.ofNameAndId(_getLogName(options), id: '${options.hashCode}');
  }

  /// 生成日志名称
  String _getLogName(RequestOptions options) {
    return '[${options.method}] ${options.uri.path}';
  }
}
