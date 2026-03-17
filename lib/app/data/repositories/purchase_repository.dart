import '../../core/network/api_response.dart';
import '../models/purchase_model.dart';
import '../providers/purchase_provider.dart';
import 'package:image_picker/image_picker.dart';

/// 进货台账仓库
class PurchaseRepository {
  final PurchaseProvider _provider = PurchaseProvider();

  /// 获取进货台账列表
  Future<PageData<PurchaseModel>> getPurchaseList({
    required int pageNum,
    required int pageSize,
    String? supplierName,
  }) async {
    return await _provider.getPurchaseList(
      pageNum: pageNum,
      pageSize: pageSize,
      supplierName: supplierName,
    );
  }

  /// 获取进货台账详情
  Future<PurchaseModel> getPurchaseDetail(int id) async {
    return await _provider.getPurchaseDetail(id);
  }

  /// 创建进货台账
  Future<PurchaseModel> createPurchase(PurchaseModel purchase) async {
    return await _provider.createPurchase(purchase.toJson());
  }

  /// 更新进货台账
  Future<PurchaseModel> updatePurchase(PurchaseModel purchase) async {
    if (purchase.id == null) {
      throw Exception('Purchase id is required for update');
    }
    return await _provider.updatePurchase(purchase.toJson());
  }

  /// 删除进货台账
  Future<void> deletePurchase(int id) async {
    await _provider.deletePurchase(id);
  }

  /// 获取进货台账列表（简化版，用于选择器）
  Future<List<PurchaseModel>> getPurchases({
    String? supplierName,
    int pageSize = 100,
  }) async {
    final result = await getPurchaseList(
      pageNum: 1,
      pageSize: pageSize,
      supplierName: supplierName,
    );
    return result.list;
  }

  /// 根据食品ID获取供应商列表
  Future<List<Map<String, dynamic>>> getFoodSuppliers(int foodId) async {
    return await _provider.getFoodSuppliers(foodId);
  }

  /// 批量上传图片
  Future<List<Map<String, dynamic>>> batchUploadImages(
    List<XFile> images,
  ) async {
    return await _provider.batchUploadImages(images);
  }
}
