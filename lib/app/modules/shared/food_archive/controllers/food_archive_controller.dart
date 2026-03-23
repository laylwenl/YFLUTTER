import 'package:get/get.dart';
import '../../../../core/mixins/pagination_mixin.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/food_model.dart';
import '../../../../data/repositories/food_repository.dart';

class FoodArchiveController extends GetxController
    with PaginationMixin<FoodModel> {
  final FoodRepository _repository = FoodRepository();

  // 使用 Mixin 提供的 items 作为列表数据
  RxList<FoodModel> get foodList => items;

  @override
  void onInit() {
    super.onInit();
    loadList();
  }

  @override
  Future<(List<FoodModel>, int)> fetchData({
    required int pageNum,
    required int pageSize,
    String? keyword,
    Map<String, dynamic>? extraParams,
  }) async {
    print('分页: 开始加载第 $pageNum 页，pageSize: $pageSize');

    try {
      final result = await _repository.getFoodList(
        pageNum: pageNum,
        pageSize: pageSize,
        foodName: keyword,
      );

      print('分页: 获取到 ${result.list.length} 条数据，总数: ${result.total}');
      return (result.list, result.total);
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
      rethrow;
    } catch (e) {
      Get.snackbar('错误', '获取食品列表失败，请稍后重试');
      rethrow;
    }
  }

  // 保留原有的方法名，内部调用 Mixin 方法
  Future<void> fetchFoodList({bool isRefresh = false}) async {
    await loadList(isRefresh: isRefresh);
  }

  Future<void> searchFood(String keyword) async {
    await search(keyword);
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
}
