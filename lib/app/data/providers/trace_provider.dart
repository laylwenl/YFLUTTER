import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/trace_models.dart';

/// 追溯查询相关 API
class TraceProvider {
  final DioClient _client = DioClient.instance;

  /// 获取企业列表
  Future<PageData<EnterpriseItem>> getEnterpriseList({
    required int pageNum,
    required int pageSize,
    String? name,
    String? enterpriseType,
  }) async {
    return await _client.get<PageData<EnterpriseItem>>(
      '/trace/purchase/enterprise/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (name != null && name.isNotEmpty) 'name': name,
        if (enterpriseType != null && enterpriseType.isNotEmpty)
          'enterpriseType': enterpriseType,
      },
      parser: (data) => PageData.fromJsonSafe<EnterpriseItem>(
        data,
        EnterpriseItem.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取企业详情
  Future<EnterpriseDetail> getEnterpriseDetail(int id) async {
    return await _client.get<EnterpriseDetail>(
      '/trace/enterprise/$id',
      parser: (data) => EnterpriseDetail.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 获取企业的供应商列表
  Future<List<SupplierItem>> getEnterpriseSupplierList({
    required int enterpriseId,
    required int pageNum,
    required int pageSize,
    String? name,
  }) async {
    return await _client.get<List<SupplierItem>>(
      '/trace/purchase/supplier/list',
      queryParameters: {
        'enterpriseId': enterpriseId,
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (name != null && name.isNotEmpty) 'name': name,
      },
      parser: (data) {
        // 处理两种可能的返回格式
        if (data is List) {
          return data
              .map((e) => SupplierItem.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (data is Map && data.containsKey('list')) {
          return (data['list'] as List)
              .map((e) => SupplierItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return <SupplierItem>[];
      },
    );
  }

  /// 获取供应商的食品列表
  Future<PageData<FoodItem>> getSupplierFoodList({
    required int supplierId,
    String? foodName,
    required int pageNum,
    required int pageSize,
  }) async {
    return await _client.get<PageData<FoodItem>>(
      '/trace/purchase/food/list',
      queryParameters: {
        'supplierId': supplierId,
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (foodName != null && foodName.isNotEmpty) 'foodName': foodName,
      },
      parser: (data) => PageData.fromJsonSafe<FoodItem>(
        data,
        FoodItem.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取企业的食品列表
  Future<PageData<FoodItem>> getEnterpriseFoodList({
    required int enterpriseId,
    required int pageNum,
    required int pageSize,
  }) async {
    return await _client.get<PageData<FoodItem>>(
      '/trace/food-enterprise/foods',
      queryParameters: {
        'enterpriseId': enterpriseId,
        'pageNum': pageNum,
        'pageSize': pageSize,
      },
      parser: (data) => PageData.fromJsonSafe<FoodItem>(
        data,
        FoodItem.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取食品追溯时间轴
  Future<FoodTraceTimeline> getFoodTraceTimeline(int foodId) async {
    return await _client.get<FoodTraceTimeline>(
      '/trace/food/timeline/$foodId',
      parser: (data) =>
          FoodTraceTimeline.fromJson(data as Map<String, dynamic>),
    );
  }
}
