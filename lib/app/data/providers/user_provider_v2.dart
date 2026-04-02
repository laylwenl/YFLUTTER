import '../../core/network/dio_client.dart';
import '../../core/network/result.dart';
import '../models/user/user_model.dart';

/// 用户 API 提供者（示例）
class UserProviderV2 {
  UserProviderV2(this._client);

  final DioClient _client;

  /// 获取当前用户信息
  Future<Result<UserModel>> getUserInfo() {
    return _client.get<UserModel>(
      '/user/info',
      parser: (data) => UserModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 修改密码
  Future<Result<void>> changePassword({required String oldPassword, required String newPassword}) {
    return _client.put<void>(
      '/user/password/change',
      data: {'oldPassword': oldPassword, 'newPassword': newPassword},
    );
  }
}
