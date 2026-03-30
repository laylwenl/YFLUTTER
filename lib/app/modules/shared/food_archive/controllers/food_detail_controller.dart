import 'package:get/get.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/food_model.dart';
import '../../../../data/repositories/food_repository.dart';
import '../../../dictionary/index.dart';
import 'food_archive_controller.dart';
import '../../../../core/utils/app_logger.dart';

class FoodDetailController extends GetxController {
  final FoodRepository _repository = FoodRepository();
  final DictionaryController _dictController = Get.find<DictionaryController>();
  final AuthController _authController = Get.find<AuthController>();

  final foodDetail = Rxn<FoodModel>();
  final isLoading = false.obs;
  final categoryOptions = <Map<String, dynamic>>[].obs;
  final sourceOptions = <Map<String, dynamic>>[].obs;

  late int foodId;
  late bool readOnly;

  // 标记是否需要刷新列表页
  bool needRefreshList = false;

  @override
  void onInit() {
    super.onInit();
    // 支持两种参数格式：直接传 int 或传 Map
    final args = Get.arguments;

    if (args is Map) {
      foodId = args['foodId'] as int? ?? 0;
      readOnly = args['readOnly'] as bool? ?? !_authController.isBusiness;
    } else {
      foodId = args as int? ?? 0;
      // 只有企业侧用户可以编辑，监管侧和超级管理员都是只读
      readOnly = !_authController.isBusiness;
    }

    if (foodId > 0) {
      _loadDictOptions();
      fetchFoodDetail();
    } else {
    }
  }

  /// 加载字典数据
  Future<void> _loadDictOptions() async {
    try {
      final results = await Future.wait([
        _dictController.getDictionaryOptionsMap(DictionaryTypes.foodCategory),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.foodSource),
      ]);

      categoryOptions.value = results[0];
      sourceOptions.value = results[1];

    } catch (e, stackTrace) {
      AppLogger.e('加载字典数据失败: $e', error: e, stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    // 如果需要刷新列表，在关闭时通知列表控制器
    if (needRefreshList) {
      try {
        // 尝试获取列表控制器并刷新
        if (Get.isRegistered<FoodArchiveController>()) {
          final listController = Get.find<FoodArchiveController>();
          listController.fetchFoodList(isRefresh: true);
        }
      } catch (e, stackTrace) {
      }
    }
    super.onClose();
  }

  Future<void> fetchFoodDetail() async {
    isLoading.value = true;
    try {
      final detail = await _repository.getFoodDetail(foodId);
      foodDetail.value = detail;
    } catch (e, stackTrace) {
      AppLogger.e('详情: 获取失败，错误=$e', error: e, stackTrace: stackTrace);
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
    } catch (e, stackTrace) {
      ToastUtil.error('删除失败，请稍后重试');
    }
  }

  /// 获取类别标签
  String getCategoryLabel(String? category) {
    if (category == null || category.isEmpty) return '-';
    final item = categoryOptions.firstWhereOrNull(
      (opt) => opt['value'].toString() == category,
    );
    return item?['label'] as String? ?? category;
  }

  /// 获取食品来源标签
  String getSourceLabel(String? source) {
    if (source == null || source.isEmpty) return '-';
    final item = sourceOptions.firstWhereOrNull(
      (opt) => opt['value'].toString() == source,
    );
    return item?['label'] as String? ?? source;
  }
}
