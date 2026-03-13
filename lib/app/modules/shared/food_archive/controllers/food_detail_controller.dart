import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/food_model.dart';
import '../../../../data/repositories/food_repository.dart';

class FoodDetailController extends GetxController {
  final FoodRepository _repository = FoodRepository();

  final foodDetail = Rxn<FoodModel>();
  final isLoading = false.obs;

  late int foodId;
  late bool readOnly;

  @override
  void onInit() {
    super.onInit();
    // 支持两种参数格式：直接传 int 或传 Map
    final args = Get.arguments;
    print('食品详情: 接收到的参数=$args, 类型=${args.runtimeType}');

    if (args is Map) {
      foodId = args['foodId'] as int? ?? 0;
      readOnly = args['readOnly'] as bool? ?? false;
      print('食品详情: Map格式 - foodId=$foodId, readOnly=$readOnly');
    } else {
      foodId = args as int? ?? 0;
      readOnly = false;
      print('食品详情: Int格式 - foodId=$foodId');
    }

    if (foodId > 0) {
      fetchFoodDetail();
    } else {
      print('食品详情: foodId无效($foodId)，不调用接口');
    }
  }

  Future<void> fetchFoodDetail() async {
    isLoading.value = true;
    try {
      print('详情: 开始获取食品详情，foodId=$foodId');
      final detail = await _repository.getFoodDetail(foodId);
      print('详情: 获取成功，食品名称=${detail.foodName}');
      foodDetail.value = detail;
    } catch (e) {
      print('详情: 获取失败，错误=$e');
      Get.snackbar('错误', '获取食品详情失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteFood() async {
    try {
      await _repository.deleteFood(foodId);
      // 使用统一的成功提示并返回方法
      await ToastUtil.successAndBack('删除成功');
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('删除失败，请稍后重试');
    }
  }
}
