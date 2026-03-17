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
      parser: (data) {
        if (data == null) {
          return FoodModel.fromJson({});
        }
        if (data is Map<String, dynamic>) {
          return FoodModel.fromJson(data);
        }
        // API 返回的是 ID（整数），创建一个空的 FoodModel
        return FoodModel.fromJson({});
      },
    );
  }

  /// 更新食品
  Future<FoodModel> updateFood(Map<String, dynamic> data) async {
    return await _client.put<FoodModel>(
      '/trace/food',
      data: data,
      parser: (data) {
        if (data == null) {
          return FoodModel.fromJson({});
        }
        if (data is Map<String, dynamic>) {
          return FoodModel.fromJson(data);
        }
        // API 返回的是 ID（整数），创建一个空的 FoodModel
        return FoodModel.fromJson({});
      },
    );
  }

  /// 删除食品
  Future<void> deleteFood(int id) async {
    await _client.delete<void>('/trace/food/$id');
  }

  /// 检查合作企业是否可以删除
  /// API 返回格式: { code: 200, message: "...", data: true/false }
  /// DioClient 会自动解包，parser 接收到的是 data 字段的值（布尔值）
  /// 其中 true 表示可以删除，false 表示不能删除
  Future<Map<String, dynamic>> checkPartnerCanDelete(
    int foodId,
    int partnerId,
  ) async {
    return await _client.get<Map<String, dynamic>>(
      '/trace/food/partner/can-delete',
      queryParameters: {'foodId': foodId, 'partnerId': partnerId},
      parser: (data) {
        // DioClient 已经自动解包，data 就是 API 响应中的 data 字段值（布尔值）
        // true = 可以删除
        // false = 不能删除
        bool canDelete = false;
        String message = '该合作企业存在关联数据，无法删除';

        print('checkPartnerCanDelete 原始数据: $data, 类型: ${data.runtimeType}');

        // 直接判断 data 是否为 true（DioClient 已自动解包）
        if (data is bool) {
          canDelete = data == true;
          print('checkPartnerCanDelete 解析结果: canDelete=$canDelete');
        } else if (data is Map<String, dynamic>) {
          // 兼容旧的响应格式
          final dataValue = data['data'];
          canDelete = dataValue == true;
          message = data['message'] ?? message;
          print(
            'checkPartnerCanDelete 解析结果: canDelete=$canDelete, message=$message',
          );
        }

        return {'canDelete': canDelete, 'message': message};
      },
    );
  }

  /// 检查食品是否存在进货台账
  Future<bool> checkPurchaseLedgerExists(int foodId) async {
    return await _client.get<bool>(
      '/trace/purchase/check-exists',
      queryParameters: {'foodId': foodId},
      parser: (data) {
        if (data is bool) return data;
        if (data is Map<String, dynamic>) {
          return data['data'] as bool? ?? false;
        }
        return false;
      },
    );
  }
}
