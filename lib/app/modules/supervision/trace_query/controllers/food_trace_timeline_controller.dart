import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/trace_models.dart';
import '../../../../data/repositories/trace_repository.dart';
import '../../../dictionary/index.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/toast_util.dart';

class FoodTraceTimelineController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final TraceRepository _repository = TraceRepository();
  final DictionaryController _dictController = Get.find<DictionaryController>();

  late TabController tabController;
  final currentTabIndex = 0.obs;

  final foodId = Rxn<int>();
  final timeline = Rxn<FoodTraceTimeline>();
  final isLoading = false.obs;

  // 字典选项缓存
  final voucherTypeOptions = <Map<String, dynamic>>[].obs;
  final acceptResultOptions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      currentTabIndex.value = tabController.index;
    });

    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      foodId.value = args['foodId'] as int?;
    } else if (args is int) {
      foodId.value = args;
    }

    if (foodId.value != null) {
      _loadDictOptions();
      fetchFoodTraceTimeline();
    } else {
      ToastUtil.error('未获取到食品ID');
      Get.back();
    }
  }

  /// 加载字典数据
  Future<void> _loadDictOptions() async {
    try {
      final results = await Future.wait([
        _dictController.getDictionaryOptionsMap(DictionaryTypes.voucherType),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.acceptResult),
      ]);

      voucherTypeOptions.value = results[0];
      acceptResultOptions.value = results[1];
    } catch (e, stackTrace) {
      AppLogger.e('加载字典数据失败: $e', error: e, stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  /// 获取食品追溯时间轴
  Future<void> fetchFoodTraceTimeline() async {
    if (foodId.value == null) return;

    isLoading.value = true;
    try {
      final data = await _repository.getFoodTraceTimeline(foodId.value!);
      timeline.value = data;
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('获取追溯时间轴失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 获取凭证类型文本
  String getVoucherTypeText(String? voucherType) {
    if (voucherType == null || voucherType.isEmpty) return '-';
    final item = voucherTypeOptions.firstWhereOrNull(
      (opt) => opt['value'].toString() == voucherType,
    );
    return item?['label'] as String? ?? voucherType;
  }

  /// 获取验收结果文本
  String getAcceptResultText(int? result) {
    if (result == null) return '-';
    final item = acceptResultOptions.firstWhereOrNull(
      (opt) => opt['value'].toString() == result.toString(),
    );
    return item?['label'] as String? ?? '-';
  }
}
