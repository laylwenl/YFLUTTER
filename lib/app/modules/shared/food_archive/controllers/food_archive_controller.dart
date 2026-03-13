import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/food_model.dart';
import '../../../../data/repositories/food_repository.dart';

class FoodArchiveController extends GetxController {
  final FoodRepository _repository = FoodRepository();

  final foodList = <FoodModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  int _pageNum = 1;
  final int _pageSize = 10;
  String _searchKeyword = '';

  @override
  void onInit() {
    super.onInit();
    fetchFoodList();
  }

  Future<void> fetchFoodList({bool isRefresh = false}) async {
    if (isRefresh) {
      _pageNum = 1;
      hasMore.value = true;
    }

    // 如果已经加载完成，不再加载
    if (!hasMore.value && !isRefresh) {
      print('分页: 已加载完成，不再加载');
      return;
    }

    if (_pageNum == 1) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    print('分页: 开始加载第 $_pageNum 页，pageSize: $_pageSize');

    try {
      final result = await _repository.getFoodList(
        pageNum: _pageNum,
        pageSize: _pageSize,
        foodName: _searchKeyword.isEmpty ? null : _searchKeyword,
      );

      print('分页: 获取到 ${result.list.length} 条数据，总数: ${result.total}');

      if (isRefresh) {
        foodList.value = result.list;
      } else {
        foodList.addAll(result.list);
      }

      // 计算是否还有更多数据：当前已加载的总数 < 总数
      final loadedCount = foodList.length;
      hasMore.value = loadedCount < result.total;
      print('分页: 已加载$loadedCount条，总数${result.total}，hasMore=${hasMore.value}');
      
      // 只有当还有更多数据时才增加页码
      if (hasMore.value) {
        _pageNum++;
        print('分页: 页码增加到 $_pageNum');
      } else {
        print('分页: 已加载全部数据');
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取食品列表失败，请稍后重试');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> searchFood(String keyword) async {
    _searchKeyword = keyword;
    _pageNum = 1;
    hasMore.value = true;
    await fetchFoodList(isRefresh: true);
  }

  Future<void> deleteFood(int id) async {
    try {
      await _repository.deleteFood(id);
      foodList.removeWhere((item) => item.id == id);
      ToastUtil.success('删除成功');
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('删除失败，请稍后重试');
    }
  }

  void loadMore() {
    print('分页: loadMore 被调用，hasMore=${hasMore.value}, isLoadingMore=${isLoadingMore.value}');
    if (hasMore.value && !isLoadingMore.value) {
      print('分页: 开始加载更多');
      fetchFoodList();
    } else {
      print('分页: 不满足加载条件，hasMore=${hasMore.value}, isLoadingMore=${isLoadingMore.value}');
    }
  }
}
