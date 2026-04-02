import '../../core/network/dio_client.dart';
import '../models/auth_model.dart';
import '../models/user_model.dart';

/// 认证相关 API
class AuthProvider {
  final DioClient _client = DioClient.instance;

  /// 用户登录
  Future<TokenInfo> login(LoginForm loginForm) async {
    return await _client.post<TokenInfo>(
      '/auth/login',
      data: loginForm.toJson(),
      parser: (data) => TokenInfo.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 刷新Token（双Token模式）
  Future<DoubleTokenInfo> refreshToken(String refreshToken) async {
    return await _client.post<DoubleTokenInfo>(
      '/auth/refresh-token',
      data: {'refreshToken': refreshToken},
      parser: (data) => DoubleTokenInfo.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 获取用户信息
  Future<UserModel> getUserInfo() async {
    return await _client.get<UserModel>(
      '/user/info',
      parser: (data) {
        final json = data as Map<String, dynamic>;
        // 后端返回的用户信息
        final userInfo = json['userInfo'] as Map<String, dynamic>? ?? json;

        return UserModel.fromJson(userInfo);
      },
    );
  }

  /// 退出登录
  Future<void> logout() async {
    await _client.get<void>('/auth/logout');
  }

  /// 修改密码
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _client.put<void>(
      '/user/password/change',
      data: {'oldPassword': oldPassword, 'newPassword': newPassword},
    );
  }

  /// 用户注册
  Future<void> register(Map<String, dynamic> data) async {
    await _client.post<void>('/auth/register', data: data);
  }
}
