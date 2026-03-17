import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/config/env_config.dart';
import '../../../core/constants/app_constants.dart';

/// 认证拦截器
class AuthInterceptor extends Interceptor {
  /// 不需要认证的接口路径
  static const List<String> _noAuthPaths = [
    '/auth/login',
    '/auth/register',
    '/user/register',
    '/system/app-agreement/version', // 协议接口无需登录
  ];

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // 检查是否需要跳过认证（用于预签名 URL）
    if (options.extra['skipAuth'] == true) {
      if (EnvConfig.enableLog) {
        print('🔓 跳过认证（预签名 URL）: ${options.path}');
      }
      handler.next(options);
      return;
    }

    // 检查是否是不需要认证的接口
    final needAuth = !_noAuthPaths.any((path) => options.path.contains(path));

    if (needAuth) {
      // 添加 Token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.keyAccessToken);

      if (token != null && token.isNotEmpty) {
        final authHeader = '${EnvConfig.tokenPrefix} $token';
        options.headers[EnvConfig.authHeaderKey] = authHeader;

        // 调试日志
        if (EnvConfig.enableLog) {
          print('🔑 添加 Token: ${EnvConfig.authHeaderKey}: $authHeader');
        }
      } else {
        // 调试日志
        if (EnvConfig.enableLog) {
          print('⚠️ Token 为空，接口: ${options.path}');
        }
      }
    } else {
      // 调试日志
      if (EnvConfig.enableLog) {
        print('🔓 跳过认证，接口: ${options.path}');
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // 处理 401 错误
    if (err.response?.statusCode == 401) {
      // Token 过期，尝试刷新
      if (EnvConfig.enableDoubleToken) {
        // 双Token模式：尝试刷新Token
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          // 刷新成功，重试原请求
          try {
            final response = await _retry(err.requestOptions);
            handler.resolve(response);
            return;
          } catch (e) {
            // 重试失败
          }
        }
      }

      // 刷新失败或单Token模式，跳转登录页
      await _clearAuthAndGoLogin();
    }

    handler.next(err);
  }

  /// 尝试刷新Token
  Future<bool> _tryRefreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString(AppConstants.keyRefreshToken);

      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      // 调用刷新Token接口
      final dio = Dio();
      final response = await dio.post(
        '${EnvConfig.baseUrl}/auth/refresh-token',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200 && response.data['code'] == 0) {
        final data = response.data['data'];
        final newAccessToken = data['accessToken'] as String;
        final accessExpiresIn = data['accessExpiresIn'] as int;

        // 保存新Token
        await prefs.setString(AppConstants.keyAccessToken, newAccessToken);
        final expireTime =
            DateTime.now().millisecondsSinceEpoch + accessExpiresIn * 1000;
        await prefs.setInt(AppConstants.keyAccessTokenExpireTime, expireTime);

        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// 重试请求
  Future<Response> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );

    final dio = Dio();
    return dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  /// 清除认证信息并跳转登录页
  Future<void> _clearAuthAndGoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyAccessToken);
    await prefs.remove(AppConstants.keyRefreshToken);
    await prefs.remove(AppConstants.keyAccessTokenExpireTime);
    await prefs.remove(AppConstants.keyRefreshTokenExpireTime);
    await prefs.remove(AppConstants.keyUserInfo);
    await prefs.remove(AppConstants.keyEnterprise);

    // 跳转到登录页
    Get.offAllNamed(AppConstants.routeLogin);
  }
}
