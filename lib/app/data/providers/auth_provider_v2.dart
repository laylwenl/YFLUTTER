import '../../core/network/dio_client.dart';
import '../../core/network/result.dart';
import '../models/auth/auth_response.dart';

/// 认证 API 提供者（示例）
///
/// 使用 DioClient 发起网络请求，返回 Result 类型。
class AuthProviderV2 {
  AuthProviderV2(this._client);

  final DioClient _client;

  /// 用户登录
  ///
  /// [username] 用户名/手机号
  /// [password] 密码
  Future<Result<AuthResponse>> login({required String username, required String password}) {
    return _client.post<AuthResponse>(
      '/auth/login',
      data: {'username': username, 'password': password},
      parser: (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 刷新 Token
  Future<Result<AuthResponse>> refreshToken(String refreshToken) {
    return _client.post<AuthResponse>(
      '/auth/refresh-token',
      data: {'refreshToken': refreshToken},
      parser: (data) => AuthResponse.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 退出登录
  Future<Result<void>> logout() {
    return _client.post<void>('/auth/logout');
  }
}
