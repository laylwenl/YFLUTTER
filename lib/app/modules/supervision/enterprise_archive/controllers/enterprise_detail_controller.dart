/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-11 09:00:46
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-26 16:50:06
 * @FilePath: /food-app-flutter/lib/app/modules/supervision/enterprise_archive/controllers/enterprise_detail_controller.dart
 */
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/enterprise_repository.dart';
import 'enterprise_archive_controller.dart';

class EnterpriseDetailController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final EnterpriseRepository _repository = EnterpriseRepository();
  final AuthController _authController = Get.find<AuthController>();

  final enterpriseDetail = Rxn<SupplierModel>();
  final isLoading = false.obs;

  late int enterpriseId;
  late bool readOnly;
  late TabController tabController;

  // 标记是否需要刷新列表页
  bool needRefreshList = false;

  @override
  void onInit() {
    super.onInit();
    // 支持两种参数格式：直接传 int 或传 Map
    final args = Get.arguments;

    if (args is Map) {
      enterpriseId = args['enterpriseId'] as int? ?? args['id'] as int? ?? 0;
      readOnly = args['readOnly'] as bool? ?? !_authController.isBusiness;
    } else {
      enterpriseId = args as int? ?? 0;
      // 只有企业侧用户可以编辑，监管侧和超级管理员都是只读
      readOnly = !_authController.isBusiness;
    }

    tabController = TabController(length: 3, vsync: this);
    if (enterpriseId > 0) {
      fetchEnterpriseDetail();
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    // 如果需要刷新列表，在关闭时通知列表控制器
    if (needRefreshList) {
      print('详情页控制器: onClose, 需要刷新列表');
      try {
        // 尝试获取列表控制器并刷新
        if (Get.isRegistered<EnterpriseArchiveController>()) {
          final listController = Get.find<EnterpriseArchiveController>();
          listController.fetchEnterpriseList(isRefresh: true);
          print('详情页控制器: 已通知列表控制器刷新');
        }
      } catch (e) {
        print('详情页控制器: 无法找到列表控制器: $e');
      }
    }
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
      // 统一处理删除成功后的提示与返回，并通知列表页刷新
      await ToastUtil.successAndBack('删除成功', withResult: true);
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('删除失败，请稍后重试');
    }
  }
}
