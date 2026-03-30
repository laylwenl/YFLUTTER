/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-26 17:56:06
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-30 17:00:45
 * @FilePath: /food-app-flutter/lib/app/core/network/interceptors/error_interceptor.dart
 */
import 'package:dio/dio.dart';

import '../../utils/toast_util.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final String errorMessage = _handleError(err);

    // 显示错误提示
    ToastUtil.error(errorMessage);

    handler.next(err);
  }

  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return '连接超时，请检查网络';
      case DioExceptionType.sendTimeout:
        return '请求超时，请稍后重试';
      case DioExceptionType.receiveTimeout:
        return '响应超时，请稍后重试';
      case DioExceptionType.badResponse:
        return _handleStatusCode(error.response?.statusCode);
      case DioExceptionType.cancel:
        return '请求已取消';
      case DioExceptionType.unknown:
        return '网络异常，请检查网络连接';
      default:
        return '未知错误';
    }
  }

  String _handleStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return '请求参数错误';
      case 401:
        return '未授权，请重新登录';
      case 403:
        return '拒绝访问';
      case 404:
        return '请求的资源不存在';
      case 500:
        return '服务器内部错误';
      case 502:
        return '网关错误';
      case 503:
        return '服务不可用';
      default:
        return '请求失败 ($statusCode)';
    }
  }
}
