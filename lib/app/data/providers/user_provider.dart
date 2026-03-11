import '../../core/network/dio_client.dart';
import '../models/user_model.dart';

class UserProvider {
  final DioClient _dioClient = DioClient.instance;

  Future<UserModel> getUserInfo() async {
    final response = await _dioClient.get('/user/info');
    return UserModel.fromJson(response.data);
  }

  Future<List<UserModel>> getUserList({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _dioClient.get(
      '/users',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
      },
    );

    return (response.data['list'] as List)
        .map((json) => UserModel.fromJson(json))
        .toList();
  }

  /// 获取最新应用信息
  Future<Map<String, dynamic>> getLatestAppInfo({
    String appCode = 'smart_food_safety_wisdom',
    String platform = '1',
  }) async {
    return await _dioClient.get<Map<String, dynamic>>(
      '/system/app-info/latest',
      queryParameters: {
        'appCode': appCode,
        'platform': platform,
      },
    );
  }
}
