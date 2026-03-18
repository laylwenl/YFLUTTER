import '../providers/enterprise_provider.dart';
import '../models/supplier_model.dart';
import '../../core/network/api_response.dart';

/// 企业档案仓库
class EnterpriseRepository {
  final EnterpriseProvider _provider = EnterpriseProvider();

  /// 获取企业列表
  Future<PageData<SupplierModel>> getEnterpriseList({
    required int pageNum,
    required int pageSize,
    String? name,
    String? enterpriseStatus,
    String? enterpriseType,
  }) async {
    return await _provider.getEnterpriseList(
      pageNum: pageNum,
      pageSize: pageSize,
      name: name,
      enterpriseStatus: enterpriseStatus,
      enterpriseType: enterpriseType,
    );
  }

  /// 获取企业详情
  Future<SupplierModel> getEnterpriseDetail(int id) async {
    return await _provider.getEnterpriseDetail(id);
  }

  /// 创建企业
  Future<SupplierModel> createEnterprise(Map<String, dynamic> data) async {
    return await _provider.createEnterprise(data);
  }

  /// 更新企业
  Future<SupplierModel> updateEnterprise(Map<String, dynamic> data) async {
    return await _provider.updateEnterprise(data);
  }

  /// 删除企业
  Future<void> deleteEnterprise(int id) async {
    return await _provider.deleteEnterprise(id);
  }

  /// 获取企业的供应商列表
  Future<PageData<SupplierModel>> getEnterpriseSupplierList({
    required int enterpriseId,
    required int pageNum,
    required int pageSize,
  }) async {
    return await _provider.getEnterpriseSupplierList(
      enterpriseId: enterpriseId,
      pageNum: pageNum,
      pageSize: pageSize,
    );
  }

  /// 检查重复企业数据
  Future<List<SupplierModel>> checkDuplicateEnterprise({
    required String creditCode,
    required String licenseNumber,
    required String name,
    required String enterpriseType,
  }) async {
    return await _provider.checkDuplicateEnterprise(
      creditCode: creditCode,
      licenseNumber: licenseNumber,
      name: name,
      enterpriseType: enterpriseType,
    );
  }
}
