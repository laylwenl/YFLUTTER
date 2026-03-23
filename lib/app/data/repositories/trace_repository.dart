import '../../core/network/api_response.dart';
import '../providers/trace_provider.dart';
import '../models/trace_models.dart';

/// 追溯查询仓库
class TraceRepository {
  final TraceProvider _provider = TraceProvider();

  /// 获取企业列表
  Future<PageData<EnterpriseItem>> getEnterpriseList({
    required int pageNum,
    required int pageSize,
    String? name,
    String? enterpriseType,
  }) async {
    return await _provider.getEnterpriseList(
      pageNum: pageNum,
      pageSize: pageSize,
      name: name,
      enterpriseType: enterpriseType,
    );
  }

  /// 获取企业详情
  Future<EnterpriseDetail> getEnterpriseDetail(int id) async {
    return await _provider.getEnterpriseDetail(id);
  }

  /// 获取企业的供应商列表
  Future<List<SupplierItem>> getEnterpriseSupplierList({
    required int enterpriseId,
    required int pageNum,
    required int pageSize,
    String? name,
  }) async {
    return await _provider.getEnterpriseSupplierList(
      enterpriseId: enterpriseId,
      pageNum: pageNum,
      pageSize: pageSize,
      name: name,
    );
  }

  /// 获取供应商的食品列表
  Future<PageData<FoodItem>> getSupplierFoodList({
    required int supplierId,
    String? foodName,
    required int pageNum,
    required int pageSize,
  }) async {
    return await _provider.getSupplierFoodList(
      supplierId: supplierId,
      foodName: foodName,
      pageNum: pageNum,
      pageSize: pageSize,
    );
  }

  /// 获取企业的食品列表
  Future<PageData<FoodItem>> getEnterpriseFoodList({
    required int enterpriseId,
    required int pageNum,
    required int pageSize,
  }) async {
    return await _provider.getEnterpriseFoodList(
      enterpriseId: enterpriseId,
      pageNum: pageNum,
      pageSize: pageSize,
    );
  }

  /// 获取食品追溯时间轴
  Future<FoodTraceTimeline> getFoodTraceTimeline(int foodId) async {
    return await _provider.getFoodTraceTimeline(foodId);
  }
}
