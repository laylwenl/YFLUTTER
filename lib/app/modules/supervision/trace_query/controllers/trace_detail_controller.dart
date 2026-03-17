import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/trace_models.dart';
import '../../../../data/repositories/trace_repository.dart';

class TraceDetailController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final TraceRepository _repository = TraceRepository();

  late TabController tabController;
  final currentTabIndex = 0.obs;

  final enterpriseId = Rxn<int>();
  final enterpriseDetail = Rxn<EnterpriseDetail>();
  final isLoading = false.obs;

  // 供应商列表
  final supplierList = <SupplierItem>[].obs;
  final isLoadingSuppliers = false.obs;

  // 食品列表
  final foodList = <FoodItem>[].obs;
  final isLoadingFoods = false.obs;
  final hasMoreFoods = true.obs;
  int _foodPageNum = 1;
  final int _foodPageSize = 10;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      currentTabIndex.value = tabController.index;
    });

    // 获取传递的企业ID
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      enterpriseId.value = args['id'] as int?;
    } else if (args is int) {
      enterpriseId.value = args;
    }

    if (enterpriseId.value != null) {
      fetchEnterpriseDetail();
      fetchSupplierList();
      fetchFoodList();
    } else {
      Get.snackbar('错误', '未获取到企业ID');
      Get.back();
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  /// 获取企业详情
  Future<void> fetchEnterpriseDetail() async {
    if (enterpriseId.value == null) return;

    isLoading.value = true;
    try {
      final detail = await _repository.getEnterpriseDetail(enterpriseId.value!);
      enterpriseDetail.value = detail;
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取企业详情失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 获取供应商列表
  Future<void> fetchSupplierList() async {
    if (enterpriseId.value == null) return;

    isLoadingSuppliers.value = true;
    try {
      final list = await _repository.getEnterpriseSupplierList(
        enterpriseId: enterpriseId.value!,
        pageNum: 1,
        pageSize: 100, // 暂时获取所有
      );
      supplierList.value = list;
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取供应商列表失败');
    } finally {
      isLoadingSuppliers.value = false;
    }
  }

  /// 获取食品列表
  Future<void> fetchFoodList({bool isLoadMore = false}) async {
    if (enterpriseId.value == null) return;

    if (isLoadingFoods.value || (hasMoreFoods.value == false && isLoadMore)) {
      return;
    }

    isLoadingFoods.value = true;
    try {
      final result = await _repository.getEnterpriseFoodList(
        enterpriseId: enterpriseId.value!,
        pageNum: _foodPageNum,
        pageSize: _foodPageSize,
      );

      if (isLoadMore) {
        foodList.addAll(result.list);
      } else {
        foodList.value = result.list;
      }

      hasMoreFoods.value = result.hasMore;
      if (hasMoreFoods.value) {
        _foodPageNum++;
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取食品列表失败');
    } finally {
      isLoadingFoods.value = false;
    }
  }

  /// 加载更多食品
  void loadMoreFoods() {
    if (hasMoreFoods.value && !isLoadingFoods.value) {
      fetchFoodList(isLoadMore: true);
    }
  }

  /// 查看供应商详情
  void viewSupplierDetail(SupplierItem supplier) {
    Get.toNamed(
      '/shared/supplier-detail',
      arguments: {'supplierId': supplier.id, 'readOnly': true},
    );
  }

  /// 供应商追溯
  void handleSupplierTrace(SupplierItem supplier) {
    Get.toNamed(
      '/supervision/supplier-foods',
      arguments: {'supplierId': supplier.id, 'supplierName': supplier.name},
    );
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
