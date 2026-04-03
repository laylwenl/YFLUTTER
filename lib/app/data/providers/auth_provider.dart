import 'package:injectable/injectable.dart';
import '../../core/network/dio_client.dart';
import '../models/auth_model.dart';
import '../models/user_model.dart';
import '../../core/network/result.dart';



/// 认证相关 API
@lazySingleton
class AuthProvider {
  final DioClient _client;

  AuthProvider(this._client);

  /// 用户登录
  Future<Result<TokenInfo>> login(LoginForm loginForm) async {
    return _client.post<TokenInfo>(
      '/auth/login',
      data: loginForm.toJson(),
      parser: (data) => TokenInfo.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 刷新Token（双Token模式）
  Future<Result<DoubleTokenInfo>> refreshToken(String refreshToken) async {
    return _client.post<DoubleTokenInfo>(
      '/auth/refresh-token',
      data: {'refreshToken': refreshToken},
      parser: (data) => DoubleTokenInfo.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 获取用户信息
  Future<Result<UserModel>> getUserInfo() async {
    return _client.get<UserModel>(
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
  Future<Result<void>> logout() async {
    return _client.get<void>('/auth/logout');
  }

  /// 修改密码
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    return _client.put<void>(
      '/user/password/change',
      data: {'oldPassword': oldPassword, 'newPassword': newPassword},
    );
  }

  /// 用户注册
  Future<Result<void>> register(Map<String, dynamic> data) async {
    return _client.post<void>('/auth/register', data: data);
  }
}
