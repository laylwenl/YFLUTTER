import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/supplier_repository.dart';

class SupplierArchiveController extends GetxController {
  final SupplierRepository _repository = SupplierRepository();

  final supplierList = <SupplierModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  int _pageNum = 1;
  final int _pageSize = 10;
  String _searchKeyword = '';

  @override
  void onInit() {
    super.onInit();
    fetchSupplierList();
  }

  Future<void> fetchSupplierList({bool isRefresh = false}) async {
    if (isRefresh) {
      _pageNum = 1;
      hasMore.value = true;
    }

    if (!hasMore.value && !isRefresh) {
      return;
    }

    if (_pageNum == 1) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    try {
      final result = await _repository.getSupplierList(
        pageNum: _pageNum,
        pageSize: _pageSize,
        supplierName: _searchKeyword.isEmpty ? null : _searchKeyword,
      );

      if (isRefresh) {
        supplierList.value = result.list;
      } else {
        supplierList.addAll(result.list);
      }

      final loadedCount = supplierList.length;
      hasMore.value = loadedCount < result.total;
      
      if (hasMore.value) {
        _pageNum++;
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取供应商列表失败，请稍后重试');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> searchSupplier(String keyword) async {
    _searchKeyword = keyword;
    _pageNum = 1;
    hasMore.value = true;
    await fetchSupplierList(isRefresh: true);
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

  void loadMore() {
    if (hasMore.value && !isLoadingMore.value) {
      fetchSupplierList();
    }
  }
}
