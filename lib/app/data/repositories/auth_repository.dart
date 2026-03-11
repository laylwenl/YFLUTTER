import '../models/auth_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../../core/services/storage_service.dart';

/// 认证仓库
class AuthRepository {
  final AuthProvider _provider = AuthProvider();

  /// 用户登录
  Future<TokenInfo> login(LoginForm loginForm) async {
    final tokenInfo = await _provider.login(loginForm);

    // 保存 Token
    final storage = await StorageService.getInstance();
    await storage.setAccessToken(tokenInfo.token);

    // 保存 Refresh Token（如果有）
    if (tokenInfo.refreshToken != null) {
      await storage.setRefreshToken(tokenInfo.refreshToken!);
    }

    // 计算并保存过期时间
    final expireTime =
        DateTime.now().millisecondsSinceEpoch + tokenInfo.expiresIn * 1000;
    await storage.setAccessTokenExpireTime(expireTime);

    return tokenInfo;
  }

  /// 刷新 Token（双Token模式）
  Future<DoubleTokenInfo> refreshToken() async {
    final storage = await StorageService.getInstance();
    final refreshToken = storage.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      throw Exception('Refresh token not found');
    }

    final tokenInfo = await _provider.refreshToken(refreshToken);

    // 保存新的 Token
    await storage.setAccessToken(tokenInfo.accessToken);
    await storage.setRefreshToken(tokenInfo.refreshToken);

    // 计算并保存过期时间
    final accessExpireTime = DateTime.now().millisecondsSinceEpoch +
        tokenInfo.accessExpiresIn * 1000;
    final refreshExpireTime = DateTime.now().millisecondsSinceEpoch +
        tokenInfo.refreshExpiresIn * 1000;

    await storage.setAccessTokenExpireTime(accessExpireTime);
    await storage.setRefreshTokenExpireTime(refreshExpireTime);

    return tokenInfo;
  }

  /// 获取用户信息
  Future<UserModel> getUserInfo() async {
    final userModel = await _provider.getUserInfo();

    // 保存用户信息
    final storage = await StorageService.getInstance();
    await storage.setUserInfo(userModel.toJson());

    return userModel;
  }

  /// 退出登录
  Future<void> logout() async {
    try {
      await _provider.logout();
    } catch (e) {
      // 忽略退出登录接口错误
    } finally {
      // 清除本地数据
      final storage = await StorageService.getInstance();
      await storage.clearAuthData();
    }
  }

  /// 修改密码
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _provider.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  /// 用户注册
  Future<void> register(Map<String, dynamic> data) async {
    await _provider.register(data);
  }

  /// 检查登录状态
  Future<bool> isLoggedIn() async {
    final storage = await StorageService.getInstance();
    final token = storage.getAccessToken();
    final isExpired = storage.isTokenExpired();

    return token != null && token.isNotEmpty && !isExpired;
  }

  /// 获取本地保存的用户信息
  Future<UserModel?> getLocalUserInfo() async {
    final storage = await StorageService.getInstance();
    final userInfoMap = storage.getUserInfo();

    if (userInfoMap == null) return null;

    return UserModel.fromJson(userInfoMap);
  }

  /// 获取本地保存的企业信息
  Future<EnterpriseModel?> getLocalEnterprise() async {
    final storage = await StorageService.getInstance();
    final enterpriseMap = storage.getEnterprise();

    if (enterpriseMap == null) return null;

    return EnterpriseModel.fromJson(enterpriseMap);
  }

  /// 保存企业信息
  Future<void> saveEnterprise(EnterpriseModel enterprise) async {
    final storage = await StorageService.getInstance();
    await storage.setEnterprise(enterprise.toJson());
  }
}
