import '../../core/network/api_response.dart';
import '../models/food_model.dart';
import '../providers/food_provider.dart';

/// 食品仓库
class FoodRepository {
  final FoodProvider _provider = FoodProvider();

  /// 获取食品列表
  Future<PageData<FoodModel>> getFoodList({
    required int pageNum,
    required int pageSize,
    String? foodName,
    int? enterpriseId,
    int? supplierId,
  }) async {
    return await _provider.getFoodList(
      pageNum: pageNum,
      pageSize: pageSize,
      foodName: foodName,
      enterpriseId: enterpriseId,
      supplierId: supplierId,
    );
  }

  /// 获取食品详情
  Future<FoodModel> getFoodDetail(int id) async {
    return await _provider.getFoodDetail(id);
  }

  /// 创建食品
  Future<FoodModel> createFood(FoodModel food) async {
    return await _provider.createFood(food.toJson());
  }

  /// 更新食品
  Future<FoodModel> updateFood(FoodModel food) async {
    if (food.id == null) {
      throw Exception('Food id is required for update');
    }
    return await _provider.updateFood(food.toJson());
  }

  /// 删除食品
  Future<void> deleteFood(int id) async {
    await _provider.deleteFood(id);
  }

  /// 获取食品列表（简化版，用于选择器）
  Future<List<FoodModel>> getFoods({
    String? foodName,
    int pageSize = 100,
  }) async {
    final result = await getFoodList(
      pageNum: 1,
      pageSize: pageSize,
      foodName: foodName,
    );
    return result.list;
  }
}
