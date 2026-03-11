import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/supplier_model.dart';

/// 企业档案相关 API
class EnterpriseProvider {
  final DioClient _client = DioClient.instance;

  /// 获取企业列表
  Future<PageData<SupplierModel>> getEnterpriseList({
    required int pageNum,
    required int pageSize,
    String? name,
    String? enterpriseStatus,
    String? enterpriseType,
  }) async {
    return await _client.get<PageData<SupplierModel>>(
      '/trace/enterprise/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (name != null) 'name': name,
        if (enterpriseStatus != null) 'enterpriseStatus': enterpriseStatus,
        if (enterpriseType != null) 'enterpriseType': enterpriseType,
      },
      parser: (data) => PageData.fromJsonSafe<SupplierModel>(
        data,
        SupplierModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取企业详情
  Future<SupplierModel> getEnterpriseDetail(int id) async {
    return await _client.get<SupplierModel>(
      '/trace/enterprise/$id',
      parser: (data) => SupplierModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 创建企业
  Future<SupplierModel> createEnterprise(Map<String, dynamic> data) async {
    return await _client.post<SupplierModel>(
      '/trace/enterprise',
      data: data,
      parser: (data) => SupplierModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 更新企业
  Future<SupplierModel> updateEnterprise(Map<String, dynamic> data) async {
    return await _client.put<SupplierModel>(
      '/trace/enterprise',
      data: data,
      parser: (data) => SupplierModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 删除企业
  Future<void> deleteEnterprise(int id) async {
    await _client.delete<void>('/trace/enterprise/$id');
  }

  /// 获取企业的供应商列表
  Future<PageData<SupplierModel>> getEnterpriseSupplierList({
    required int enterpriseId,
    required int pageNum,
    required int pageSize,
  }) async {
    return await _client.get<PageData<SupplierModel>>(
      '/trace/enterprise-supplier/suppliers',
      queryParameters: {
        'enterpriseId': enterpriseId,
        'pageNum': pageNum,
        'pageSize': pageSize,
      },
      parser: (data) => PageData.fromJsonSafe<SupplierModel>(
        data,
        SupplierModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }
}
