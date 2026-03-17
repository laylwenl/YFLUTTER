import 'package:get/get.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/food_model.dart';
import '../../../../data/repositories/food_repository.dart';
import '../../../dictionary/index.dart';
import 'food_archive_controller.dart';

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
    print('食品详情: 接收到的参数=$args, 类型=${args.runtimeType}');

    if (args is Map) {
      foodId = args['foodId'] as int? ?? 0;
      readOnly = args['readOnly'] as bool? ?? !_authController.isBusiness;
      print('食品详情: Map格式 - foodId=$foodId, readOnly=$readOnly');
    } else {
      foodId = args as int? ?? 0;
      // 只有企业侧用户可以编辑，监管侧和超级管理员都是只读
      readOnly = !_authController.isBusiness;
      print(
        '食品详情: Int格式 - foodId=$foodId, readOnly=$readOnly (企业侧=${_authController.isBusiness})',
      );
    }

    if (foodId > 0) {
      _loadDictOptions();
      fetchFoodDetail();
    } else {
      print('食品详情: foodId无效($foodId)，不调用接口');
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

      print(
        '字典加载成功 - 类别: ${categoryOptions.length}, 来源: ${sourceOptions.length}',
      );
    } catch (e) {
      print('加载字典数据失败: $e');
    }
  }

  @override
  void onClose() {
    // 如果需要刷新列表，在关闭时通知列表控制器
    if (needRefreshList) {
      print('食品详情: onClose, 需要刷新列表');
      try {
        // 尝试获取列表控制器并刷新
        if (Get.isRegistered<FoodArchiveController>()) {
          final listController = Get.find<FoodArchiveController>();
          listController.fetchFoodList(isRefresh: true);
          print('食品详情: 已通知列表控制器刷新');
        }
      } catch (e) {
        print('食品详情: 无法找到列表控制器: $e');
      }
    }
    super.onClose();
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
