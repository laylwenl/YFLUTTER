import 'package:injectable/injectable.dart';
import '../../core/network/dio_client.dart';
import '../models/user_model.dart';
import '../../core/network/result.dart';

/// 用户数据源
@lazySingleton
class UserProvider {
  final DioClient _dioClient;

  UserProvider(this._dioClient);

  Future<Result<UserModel>> getUserInfo() async {
    return _dioClient.get(
      '/user/info',
      parser: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Result<List<UserModel>>> getUserList({
    int page = 1,
    int pageSize = 20,
  }) async {
    return _dioClient.get(
      '/users',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
      parser: (json) {
        final data = json as Map<String, dynamic>;
        final list = data['list'] as List;
        return list.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  /// 获取最新应用信息
  Future<Result<Map<String, dynamic>>> getLatestAppInfo({
    String appCode = 'y_flutter_core',
    String platform = '1',
  }) async {
    return _dioClient.get<Map<String, dynamic>>(
      '/system/app-info/latest',
      queryParameters: {
        'appCode': appCode,
        'platform': platform,
      },
    );
  }
}
