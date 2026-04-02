import '../../core/services/storage_service.dart';
import '../models/auth_model.dart';
import '../models/user_model.dart';

/// 认证仓库（Mock 实现 - 用于演示）
class AuthRepository {
  /// 用户登录（Mock - 任何账号密码都能登录）
  Future<TokenInfo> login(LoginForm loginForm) async {
    // Mock 延迟，模拟网络请求
    await Future.delayed(const Duration(milliseconds: 500));

    // 生成 Mock Token
    final mockToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    final tokenInfo = TokenInfo(
      token: mockToken,
      expiresIn: 7200, // 2小时
      refreshToken: 'mock_refresh_token',
    );

    // 保存 Token
    final storage = await StorageService.getInstance();
    await storage.setAccessToken(tokenInfo.token);

    if (tokenInfo.refreshToken != null) {
      await storage.setRefreshToken(tokenInfo.refreshToken!);
    }

    // 计算并保存过期时间
    final expireTime = DateTime.now().millisecondsSinceEpoch + tokenInfo.expiresIn * 1000;
    await storage.setAccessTokenExpireTime(expireTime);

    return tokenInfo;
  }

  /// 获取用户信息（Mock）
  Future<UserModel> getUserInfo() async {
    // Mock 延迟
    await Future.delayed(const Duration(milliseconds: 300));

    // 生成 Mock 用户信息
    final userModel = UserModel(
      userId: 1,
      username: 'demo_user',
      nickname: '演示用户',
      avatar: 'https://via.placeholder.com/150',
      roleCategory: 'user',
      roleCode: 'USER',
      roleName: '普通用户',
    );

    // 保存用户信息
    final storage = await StorageService.getInstance();
    await storage.setUserInfo(userModel.toJson());

    return userModel;
  }

  /// 退出登录
  Future<void> logout() async {
    final storage = await StorageService.getInstance();
    await storage.clearAuthData();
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
}
