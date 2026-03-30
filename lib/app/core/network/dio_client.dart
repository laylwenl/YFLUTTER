import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../config/env_config.dart';
import 'api_exception.dart';
import 'api_response.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/fconsole_interceptor.dart';

class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.baseUrl,
        connectTimeout: const Duration(milliseconds: EnvConfig.connectTimeout),
        receiveTimeout: const Duration(milliseconds: EnvConfig.receiveTimeout),
        headers: {'Accept': 'application/json'},
      ),
    );

    // 添加拦截器
    _dio.interceptors.addAll([
      if (kDebugMode || kProfileMode) FConsoleInterceptor(), // 只在测试包启用
      if (EnvConfig.enableLog)
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
        ),
      AuthInterceptor(),
    ]);
  }
  static DioClient? _instance;
  late Dio _dio;

  static DioClient get instance {
    _instance ??= DioClient._internal();
    return _instance!;
  }

  Dio get dio => _dio;

  /// 处理响应，自动解析到 data 层级
  T _handleResponse<T>(Response response, T Function(dynamic)? parser) {
    final apiResponse = ApiResponse.fromJson(response.data as Map<String, dynamic>, parser);

    if (!apiResponse.isSuccess) {
      throw ApiException(code: apiResponse.code, message: apiResponse.msg);
    }

    return apiResponse.data as T;
  }

  /// GET 请求 - 直接返回 data
  ///
  /// [path] 请求路径
  /// [queryParameters] 查询参数
  /// [parser] 数据解析器，用于将 data 转换为指定类型
  ///
  /// 示例：
  /// ```dart
  /// // 返回 Map
  /// final data = await DioClient.instance.get<Map<String, dynamic>>('/user/info');
  ///
  /// // 返回自定义对象
  /// final user = await DioClient.instance.get<UserModel>(
  ///   '/user/info',
  ///   parser: (data) => UserModel.fromJson(data),
  /// );
  ///
  /// // 返回分页数据
  /// final pageData = await DioClient.instance.get<PageData<CylinderModel>>(
  ///   '/cylinder/list',
  ///   parser: (data) => PageData.fromJson(data, CylinderModel.fromJson),
  /// );
  /// ```
  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? parser,
  }) async {
    final response = await _dio.get(path, queryParameters: queryParameters, options: options);
    return _handleResponse<T>(response, parser);
  }

  /// POST 请求 - 直接返回 data
  Future<T> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? parser,
  }) async {
    final response = await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return _handleResponse<T>(response, parser);
  }

  /// PUT 请求 - 直接返回 data
  Future<T> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? parser,
  }) async {
    final response = await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return _handleResponse<T>(response, parser);
  }

  /// DELETE 请求 - 直接返回 data
  Future<T> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic)? parser,
  }) async {
    final response = await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
    return _handleResponse<T>(response, parser);
  }

  /// 文件上传 - 直接返回 data
  Future<T> upload<T>(
    String path,
    FormData formData, {
    ProgressCallback? onSendProgress,
    T Function(dynamic)? parser,
  }) async {
    final response = await _dio.post(path, data: formData, onSendProgress: onSendProgress);
    return _handleResponse<T>(response, parser);
  }

  /// 上传单个文件 - 便捷方法
  ///
  /// [path] 请求路径
  /// [filePath] 文件路径
  /// [data] 额外的表单数据
  /// [onSendProgress] 上传进度回调
  /// [parser] 数据解析器
  Future<T> uploadFile<T>(
    String path, {
    required String filePath,
    Map<String, dynamic>? data,
    ProgressCallback? onSendProgress,
    T Function(dynamic)? parser,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      if (data != null) ...data,
    });

    return upload<T>(path, formData, onSendProgress: onSendProgress, parser: parser);
  }

  /// 下载文件
  ///
  /// [url] 文件 URL（可以是完整 URL 或相对路径）
  /// [savePath] 保存路径
  /// [onReceiveProgress] 下载进度回调
  /// [skipAuth] 是否跳过认证拦截器（用于预签名 URL，如 MinIO）
  Future<void> download(
    String url,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool skipAuth = false,
  }) async {
    if (skipAuth) {
      // 对于预签名 URL，使用独立的 Dio 实例，不添加任何拦截器
      final plainDio = Dio(
        BaseOptions(
          connectTimeout: const Duration(milliseconds: EnvConfig.connectTimeout),
          receiveTimeout: const Duration(milliseconds: EnvConfig.receiveTimeout),
        ),
      );

      await plainDio.download(
        url,
        savePath,
        queryParameters: queryParameters,
        options: options,
        onReceiveProgress: onReceiveProgress,
      );
    } else {
      // 普通下载，使用配置好的 dio 实例
      await _dio.download(
        url,
        savePath,
        queryParameters: queryParameters,
        options: options,
        onReceiveProgress: onReceiveProgress,
      );
    }
  }

  /// 原始请求方法（不解析，返回完整 Response）
  Future<Response> request(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String method = 'GET',
  }) async {
    return await _dio.request(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options?.copyWith(method: method) ?? Options(method: method),
    );
  }
}
