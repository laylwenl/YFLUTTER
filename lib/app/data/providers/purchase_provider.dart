import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/purchase_model.dart';

/// 进货台账相关 API
class PurchaseProvider {
  final DioClient _client = DioClient.instance;

  /// 获取进货台账列表
  Future<PageData<PurchaseModel>> getPurchaseList({
    required int pageNum,
    required int pageSize,
    String? supplierName,
  }) async {
    return await _client.get<PageData<PurchaseModel>>(
      '/trace/purchase/ledger/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (supplierName != null) 'supplierName': supplierName,
      },
      parser: (data) => PageData.fromJsonSafe<PurchaseModel>(
        data,
        PurchaseModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取进货台账详情
  Future<PurchaseModel> getPurchaseDetail(int id) async {
    return await _client.get<PurchaseModel>(
      '/trace/purchase/ledger/$id',
      parser: (data) => PurchaseModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 创建进货台账
  Future<PurchaseModel> createPurchase(Map<String, dynamic> data) async {
    return await _client.post<PurchaseModel>(
      '/trace/purchase/ledger',
      data: data,
      parser: (data) => PurchaseModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 更新进货台账
  Future<PurchaseModel> updatePurchase(Map<String, dynamic> data) async {
    return await _client.put<PurchaseModel>(
      '/trace/purchase/ledger',
      data: data,
      parser: (data) => PurchaseModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 删除进货台账
  Future<void> deletePurchase(int id) async {
    await _client.delete<void>('/trace/purchase/ledger/$id');
  }
}
