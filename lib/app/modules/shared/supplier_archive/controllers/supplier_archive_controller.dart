import 'package:get/get.dart';
import '../../../../core/mixins/pagination_mixin.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/supplier_repository.dart';

class SupplierArchiveController extends GetxController
    with PaginationMixin<SupplierModel> {
  final SupplierRepository _repository = SupplierRepository();

  // 使用 Mixin 提供的 items 作为列表数据
  RxList<SupplierModel> get supplierList => items;

  @override
  void onInit() {
    super.onInit();
    loadList();
  }

  @override
  Future<(List<SupplierModel>, int)> fetchData({
    required int pageNum,
    required int pageSize,
    String? keyword,
    Map<String, dynamic>? extraParams,
  }) async {
    try {
      final result = await _repository.getSupplierList(
        pageNum: pageNum,
        pageSize: pageSize,
        supplierName: keyword,
      );

      return (result.list, result.total);
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
      rethrow;
    } catch (e) {
      Get.snackbar('错误', '获取供应商列表失败，请稍后重试');
      rethrow;
    }
  }

  // 保留原有的方法名，内部调用 Mixin 方法
  Future<void> fetchSupplierList({bool isRefresh = false}) async {
    await loadList(isRefresh: isRefresh);
  }

  Future<void> searchSupplier(String keyword) async {
    await search(keyword);
  }

  Future<void> deleteSupplier(int id) async {
    try {
      await _repository.deleteSupplier(id);
      supplierList.removeWhere((item) => item.id == id);
      ToastUtil.success('删除成功');
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('删除失败，请稍后重试');
    }
  }
}
