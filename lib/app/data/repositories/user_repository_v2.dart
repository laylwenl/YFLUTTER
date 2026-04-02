import 'package:dio/dio.dart';

import '../../core/errors/failures.dart';
import '../../core/network/result.dart';
import '../models/user/user_model.dart';
import '../providers/user_provider_v2.dart';

/// 用户仓库（示例）
///
/// 封装 UserProviderV2，将网络异常转换为 Result<T> 类型。
class UserRepositoryV2 {
  UserRepositoryV2(this._provider);

  final UserProviderV2 _provider;

  /// 获取当前用户信息
  Future<Result<UserModel>> getUserInfo() async {
    try {
      return await _provider.getUserInfo();
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e) {
      return Result.failure(Failure.unknown(message: e.toString()));
    }
  }

  /// 修改密码
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      return await _provider.changePassword(oldPassword: oldPassword, newPassword: newPassword);
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e) {
      return Result.failure(Failure.unknown(message: e.toString()));
    }
  }

  Failure _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const Failure.network(message: '网络超时');
      case DioExceptionType.connectionError:
        return const Failure.network(message: '网络连接失败');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 0;
        if (statusCode == 401) {
          return const Failure.unauthorized(message: '登录已过期');
        }
        return Failure.server(message: e.response?.data?['msg'] ?? '服务器错误', code: statusCode);
      default:
        return Failure.unknown(message: e.message ?? '未知错误');
    }
  }
}
