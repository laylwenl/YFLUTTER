import 'package:dio/dio.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/errors/failures.dart';
import '../../core/network/result.dart';
import '../../core/services/storage_service.dart';
import '../models/auth/auth_response.dart';
import '../providers/auth_provider_v2.dart';

/// 认证仓库（示例）
///
/// 封装 AuthProviderV2，将网络异常转换为 Result<T> 类型。
class AuthRepositoryV2 {
  AuthRepositoryV2(this._provider, this._storage);

  final AuthProviderV2 _provider;
  final StorageService _storage;

  /// 用户登录
  Future<Result<AuthResponse>> login({required String username, required String password}) async {
    try {
      final result = await _provider.login(username: username, password: password);
      if (result.isSuccess && result.dataOrNull != null) {
        await _saveTokens(result.dataOrNull!);
      }
      return result;
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e) {
      return Result.failure(Failure.unknown(message: e.toString()));
    }
  }

  /// 退出登录
  Future<Result<void>> logout() async {
    try {
      final result = await _provider.logout();
      await _clearTokens();
      return result;
    } catch (e) {
      // 即使接口失败也清除本地数据
      await _clearTokens();
      return const Result.success(null);
    }
  }

  /// 保存 Token 到本地存储
  Future<void> _saveTokens(AuthResponse response) async {
    await _storage.setString(StorageKeys.token, response.accessToken);
    if (response.refreshToken != null) {
      await _storage.setString(StorageKeys.refreshToken, response.refreshToken!);
    }
    if (response.expiresAt != null) {
      await _storage.setInt(StorageKeys.tokenExpiry, response.expiresAt!);
    }
  }

  Future<void> _clearTokens() async {
    await _storage.remove(StorageKeys.token);
    await _storage.remove(StorageKeys.refreshToken);
    await _storage.remove(StorageKeys.tokenExpiry);
    await _storage.remove(StorageKeys.userId);
    await _storage.remove(StorageKeys.userInfo);
  }

  Failure _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const Failure.network(message: '网络超时，请检查网络连接');
      case DioExceptionType.connectionError:
        return const Failure.network(message: '网络连接失败');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 0;
        if (statusCode == 401) {
          return const Failure.unauthorized(message: '登录已过期，请重新登录');
        }
        return Failure.server(message: e.response?.data?['msg'] ?? '服务器错误', code: statusCode);
      default:
        return Failure.unknown(message: e.message ?? '未知错误');
    }
  }
}
