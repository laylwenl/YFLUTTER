import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/trace_models.dart';
import '../../../../data/repositories/trace_repository.dart';

class SupplierFoodsController extends GetxController {
  final TraceRepository _repository = TraceRepository();

  final supplierId = Rxn<int>();
  final supplierName = ''.obs;
  final foodList = <FoodItem>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  int _pageNum = 1;
  final int _pageSize = 10;

  @override
  void onInit() {
    super.onInit();

    // 获取传递的参数
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      if (args.containsKey('supplierId')) {
        supplierId.value = args['supplierId'] as int;
      }
      if (args.containsKey('supplierName')) {
        supplierName.value = args['supplierName'] as String;
      }

      if (supplierId.value != null) {
        fetchFoodList();
      } else {
        Get.snackbar('错误', '未获取到供应商ID');
        Get.back();
      }
    } else {
      Get.snackbar('错误', '参数错误');
      Get.back();
    }
  }

  /// 获取供应商的食品列表
  Future<void> fetchFoodList({bool isLoadMore = false}) async {
    if (supplierId.value == null) return;

    if (isLoadMore) {
      if (!hasMore.value || isLoadingMore.value) return;
      isLoadingMore.value = true;
    } else {
      if (isLoading.value) return;
      isLoading.value = true;
      _pageNum = 1;
      hasMore.value = true;
    }

    try {
      final result = await _repository.getSupplierFoodList(
        enterpriseId: supplierId.value!,
        source: 2, // 2表示供应商
        pageNum: _pageNum,
        pageSize: _pageSize,
      );

      if (isLoadMore) {
        foodList.addAll(result.list);
      } else {
        foodList.value = result.list;
      }

      hasMore.value = result.hasMore;
      if (hasMore.value) {
        _pageNum++;
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取食品列表失败');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// 加载更多
  void loadMore() {
    if (hasMore.value && !isLoadingMore.value) {
      fetchFoodList(isLoadMore: true);
    }
  }

  /// 查看食品详情
  void viewFoodDetail(FoodItem food) {
    Get.toNamed(
      '/shared/food-detail',
      arguments: {'foodId': food.id, 'readOnly': true},
    );
  }

  /// 食品追溯
  void handleFoodTrace(FoodItem food) {
    Get.toNamed(
      '/supervision/food-trace-timeline',
      arguments: {'foodId': food.id},
    );
  }
}
