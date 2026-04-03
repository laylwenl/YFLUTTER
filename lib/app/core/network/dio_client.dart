import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../config/config_service.dart';
import '../errors/failures.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'result.dart';

/// HTTP 客户端，基于 Dio 封装，统一处理请求、响应和错误
@lazySingleton
class DioClient {
  DioClient(this._talker, this._config) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _config.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    _setupInterceptors();
  }

  final Talker _talker;
  final ConfigService _config;
  late final Dio _dio;

  void _setupInterceptors() {
    _dio.interceptors.addAll([
      AuthInterceptor(),
      RetryInterceptor(dio: _dio),
      TalkerDioLogger(
        talker: _talker,
        settings: const TalkerDioLoggerSettings(
          printRequestHeaders: true,
          printResponseHeaders: false,
          printResponseMessage: true,
        ),
      ),
    ]);
  }

  /// 更新 baseUrl（环境切换时调用）
  void setBaseUrl(String baseUrl) => _dio.options.baseUrl = baseUrl;

  /// 更新认证 Token
  void setToken(String? token) {
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? parser,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _request(
        () => _dio.get<dynamic>(
          path,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
        parser,
        'GET $path',
      );

  Future<Result<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? parser,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _request(
        () => _dio.post<dynamic>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
        parser,
        'POST $path',
      );

  Future<Result<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? parser,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _request(
        () => _dio.put<dynamic>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
        parser,
        'PUT $path',
      );

  Future<Result<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? parser,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _request(
        () => _dio.delete<dynamic>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: options,
          cancelToken: cancelToken,
        ),
        parser,
        'DELETE $path',
      );

  /// 文件上传
  Future<Result<T>> upload<T>(
    String path,
    FormData formData, {
    T Function(dynamic)? parser,
    void Function(int, int)? onSendProgress,
    CancelToken? cancelToken,
  }) =>
      _request(
        () => _dio.post<dynamic>(
          path,
          data: formData,
          options: Options(contentType: 'multipart/form-data'),
          onSendProgress: onSendProgress,
          cancelToken: cancelToken,
        ),
        parser,
        'UPLOAD $path',
      );

  /// 文件下载
  Future<Result<void>> download(
    String url,
    String savePath, {
    void Function(int, int)? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      await _dio.download(
        url,
        savePath,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_handleDioError(e));
    } catch (e, s) {
      _talker.error('DOWNLOAD $url 失败', e, s);
      return Result.failure(Failure.unknown(message: e.toString()));
    }
  }

  // ─── 内部方法 ─────────────────────────────────────────────────────────────

  Future<Result<T>> _request<T>(
    Future<Response<dynamic>> Function() request,
    T Function(dynamic)? parser,
    String tag,
  ) async {
    try {
      final response = await request();
      return _parseResponse<T>(response, parser);
    } on DioException catch (e) {
      return Result.failure(_handleDioError(e));
    } catch (e, s) {
      _talker.error('$tag 未知错误', e, s);
      return Result.failure(Failure.unknown(message: e.toString()));
    }
  }

  Result<T> _parseResponse<T>(
    Response<dynamic> response,
    T Function(dynamic)? parser,
  ) {
    try {
      final data = response.data;
      if (parser != null) {
        return Result.success(parser(data));
      }
      return Result.success(data as T);
    } catch (e, s) {
      _talker.error('响应解析失败', e, s);
      return Result.failure(
        const Failure.parse(message: '数据格式错误，请联系客服'),
      );
    }
  }

  Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const Failure.network(message: '网络连接超时，请检查网络设置');
      case DioExceptionType.connectionError:
        return const Failure.network(message: '网络连接失败，请检查网络设置');
      case DioExceptionType.cancel:
        return const Failure.unknown(message: '请求已取消');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        if (statusCode == 401) {
          return const Failure.unauthorized(message: '登录已过期，请重新登录');
        }
        if (statusCode == 403) {
          return const Failure.server(message: '没有权限访问', code: 403);
        }
        final msg = _extractServerMessage(error.response?.data) ?? '服务器错误 ($statusCode)';
        return Failure.server(message: msg, code: statusCode);
      default:
        return Failure.network(
          message: error.message ?? '网络请求失败，请稍后重试',
        );
    }
  }

  String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String? ?? data['msg'] as String?;
    }
    return null;
  }
}
