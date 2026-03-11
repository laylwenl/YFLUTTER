import '../../core/network/api_response.dart';
import '../models/supplier_model.dart';
import '../providers/supplier_provider.dart';

/// 供应商仓库
class SupplierRepository {
  final SupplierProvider _provider = SupplierProvider();

  /// 获取供应商列表
  Future<PageData<SupplierModel>> getSupplierList({
    required int pageNum,
    required int pageSize,
    String? supplierName,
  }) async {
    return await _provider.getSupplierList(
      pageNum: pageNum,
      pageSize: pageSize,
      supplierName: supplierName,
    );
  }

  /// 获取供应商详情
  Future<SupplierModel> getSupplierDetail(int id) async {
    return await _provider.getSupplierDetail(id);
  }

  /// 创建供应商
  Future<SupplierModel> createSupplier(SupplierModel supplier) async {
    return await _provider.createSupplier(supplier.toJson());
  }

  /// 更新供应商
  Future<SupplierModel> updateSupplier(SupplierModel supplier) async {
    if (supplier.id == null) {
      throw Exception('Supplier id is required for update');
    }
    return await _provider.updateSupplier(supplier.toJson());
  }

  /// 删除供应商
  Future<void> deleteSupplier(int id) async {
    await _provider.deleteSupplier(id);
  }

  /// 获取供应商列表（简化版，用于选择器）
  Future<List<SupplierModel>> getSuppliers({
    String? supplierName,
    int pageSize = 100,
  }) async {
    final result = await getSupplierList(
      pageNum: 1,
      pageSize: pageSize,
      supplierName: supplierName,
    );
    return result.list;
  }
}
