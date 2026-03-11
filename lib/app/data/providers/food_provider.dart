import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/food_model.dart';

/// 食品相关 API
class FoodProvider {
  final DioClient _client = DioClient.instance;

  /// 获取食品列表
  Future<PageData<FoodModel>> getFoodList({
    required int pageNum,
    required int pageSize,
    String? foodName,
    int? enterpriseId,
    int? supplierId,
  }) async {
    return await _client.get<PageData<FoodModel>>(
      '/trace/food/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (foodName != null) 'foodName': foodName,
        if (enterpriseId != null) 'enterpriseId': enterpriseId,
        if (supplierId != null) 'supplierId': supplierId,
      },
      parser: (data) => PageData.fromJsonSafe<FoodModel>(
        data,
        FoodModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取食品详情
  Future<FoodModel> getFoodDetail(int id) async {
    return await _client.get<FoodModel>(
      '/trace/food/$id',
      parser: (data) {
        if (data is Map<String, dynamic>) {
          return FoodModel.fromJson(data);
        }
        throw Exception(
          'Invalid food detail response: expected Map but got ${data.runtimeType}',
        );
      },
    );
  }

  /// 创建食品
  Future<FoodModel> createFood(Map<String, dynamic> data) async {
    return await _client.post<FoodModel>(
      '/trace/food',
      data: data,
      parser: (data) => FoodModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 更新食品
  Future<FoodModel> updateFood(Map<String, dynamic> data) async {
    return await _client.put<FoodModel>(
      '/trace/food',
      data: data,
      parser: (data) => FoodModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 删除食品
  Future<void> deleteFood(int id) async {
    await _client.delete<void>('/trace/food/$id');
  }
}
