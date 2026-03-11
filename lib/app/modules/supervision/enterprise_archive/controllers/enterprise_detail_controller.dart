import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/enterprise_repository.dart';

class EnterpriseDetailController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final EnterpriseRepository _repository = EnterpriseRepository();

  final enterpriseDetail = Rxn<SupplierModel>();
  final isLoading = false.obs;

  late int enterpriseId;
  late TabController tabController;

  @override
  void onInit() {
    super.onInit();
    enterpriseId = Get.arguments as int? ?? 0;
    tabController = TabController(length: 3, vsync: this);
    if (enterpriseId > 0) {
      fetchEnterpriseDetail();
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  Future<void> fetchEnterpriseDetail() async {
    isLoading.value = true;
    try {
      final detail = await _repository.getEnterpriseDetail(enterpriseId);
      enterpriseDetail.value = detail;
    } catch (e) {
      Get.snackbar('错误', '获取企业详情失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteEnterprise() async {
    try {
      await _repository.deleteEnterprise(enterpriseId);
      Get.snackbar('成功', '删除成功');
      Get.back(result: true);
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '删除失败，请稍后重试');
    }
  }
}
