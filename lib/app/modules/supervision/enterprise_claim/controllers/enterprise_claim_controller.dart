import 'dart:async';
import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/organization_model.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/organization_repository.dart';
import '../../../../data/repositories/enterprise_repository.dart';
import '../../../../routes/app_pages.dart';
import '../../../../core/utils/app_logger.dart';

class EnterpriseClaimController extends GetxController {
  final OrganizationRepository _organizationRepository =
      OrganizationRepository();
  final EnterpriseRepository _enterpriseRepository = EnterpriseRepository();

  // 组织机构数据
  final organizationTree = <OrganizationModel>[].obs;
  final selectedOrganizations = <Map<String, dynamic>>[].obs;

  // 企业列表数据
  final selectedEnterprises = <SupplierModel>[].obs;
  final filteredEnterprises = <SupplierModel>[].obs;

  // 搜索相关
  final searchKeyword = ''.obs;
  Timer? _debounceTimer;

  // 加载状态
  final isLoading = false.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    // 初始化过滤列表
    filteredEnterprises.value = selectedEnterprises;
  }

  @override
  void onReady() {
    super.onReady();
    _loadOrganizationTree();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    super.onClose();
  }

  /// 搜索企业
  void onSearchChanged(String keyword) {
    // 取消之前的定时器
    _debounceTimer?.cancel();

    // 设置新的定时器，500ms 后执行搜索
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      searchKeyword.value = keyword.trim();
      _filterEnterprises();
    });
  }

  /// 过滤企业列表
  void _filterEnterprises() {
    if (searchKeyword.value.isEmpty) {
      filteredEnterprises.value = selectedEnterprises;
    } else {
      filteredEnterprises.value = selectedEnterprises
          .where((enterprise) => enterprise.name.contains(searchKeyword.value))
          .toList();
    }
  }

  /// 加载组织机构树
  Future<void> _loadOrganizationTree() async {
    try {
      isLoading.value = true;
      final tree = await _organizationRepository.getOrganizationTree();
      organizationTree.value = tree;
    } on ApiException catch (e) {
      BrnToast.show(e.message, Get.context!);
    } catch (e, stackTrace) {
      AppLogger.e('加载组织机构失败: $e', error: e, stackTrace: stackTrace);
      BrnToast.show('加载组织机构失败', Get.context!);
    } finally {
      isLoading.value = false;
    }
  }

  /// 将组织机构树转换为树形选择器数据格式
  List<Map<String, dynamic>> _convertToTreeData(
    List<OrganizationModel> organizations,
  ) {
    return organizations.map((org) => _buildTreeNode(org)).toList();
  }

  /// 递归构建树节点
  Map<String, dynamic> _buildTreeNode(OrganizationModel org) {
    return {
      'id': org.id,
      'name': org.name ?? '',
      'children': org.children != null && org.children!.isNotEmpty
          ? org.children!.map((child) => _buildTreeNode(child)).toList()
          : [],
    };
  }

  /// 选择组织机构
  Future<void> selectOrganization(BuildContext context) async {
    // 如果正在加载，提示用户等待
    if (isLoading.value) {
      BrnToast.show('组织机构数据加载中，请稍候...', context);
      return;
    }

    // 如果加载完成但数据为空，提示错误
    if (organizationTree.isEmpty) {
      BrnToast.show('组织机构数据加载失败，请返回重试', context);
      return;
    }

    final treeData = _convertToTreeData(organizationTree);
    final currentSelectedIds = selectedOrganizations
        .map((e) => e['id'])
        .toList();

    await Get.toNamed(
      Routes.TREE_SELECTOR,
      arguments: {
        'title': '选择组织机构',
        'isMultiSelect': false, // 单选模式
        'showSearch': true,
        'treeData': treeData,
        'selectedIds': currentSelectedIds,
        'onConfirm': (List<Map<String, dynamic>> selected) {
          if (selected.isNotEmpty) {
            selectedOrganizations.value = selected;
          }
        },
      },
    );

    // 返回后，如果选择了组织机构，自动加载该组织下已认领的企业列表
    if (selectedOrganizations.isNotEmpty) {
      await _loadOrgEnterprises(selectedOrganizations.first['id'] as int);
    }
  }

  /// 加载组织机构下已认领的企业列表
  Future<void> _loadOrgEnterprises(int orgId) async {
    try {

      // 显示加载提示
      isLoading.value = true;

      // 调用接口获取企业列表
      final enterprises = await _enterpriseRepository.getOrgEnterpriseList(
        orgId: orgId,
      );


      // 更新已选企业列表
      selectedEnterprises.value = enterprises;

      // 同步更新过滤列表
      _filterEnterprises();

      if (enterprises.isNotEmpty) {
        BrnToast.show('已加载 ${enterprises.length} 家已认领企业', Get.context!);
      }
    } catch (e, stackTrace) {
      AppLogger.e('加载企业列表失败: $e', error: e, stackTrace: stackTrace);
      BrnToast.show('加载企业列表失败', Get.context!);
      // 清空企业列表
      selectedEnterprises.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// 获取选中的组织机构名称
  String getOrganizationLabel() {
    if (selectedOrganizations.isEmpty) return '';
    return selectedOrganizations.map((e) => e['name']).join('、');
  }

  /// 选择企业
  Future<void> selectEnterprises(BuildContext context) async {

    // 先获取已认领的企业ID列表
    List<int> disabledEnterpriseIds = [];

    // 如果已选择组织机构，加载该组织下已认领的企业
    if (selectedOrganizations.isNotEmpty) {
      try {
        // 获取第一个选中的组织机构ID
        final firstOrgId = selectedOrganizations.first['id'] as int?;

        if (firstOrgId != null) {
          disabledEnterpriseIds = await _enterpriseRepository.getOrgEnterprises(
            orgId: firstOrgId,
          );
        } else {
        }
      } catch (e, stackTrace) {
        AppLogger.e('获取已认领企业列表失败: $e', error: e, stackTrace: stackTrace);
        // 继续执行，只是不禁用任何项
      }
    } else {
    }

    final currentSelectedIds = selectedEnterprises.map((e) => e.id).toList();

    await Get.toNamed(
      Routes.PAGINATED_SELECTOR,
      arguments: {
        'title': '认领企业',
        'isMultiSelect': true,
        'selectedIds': currentSelectedIds,
        'disabledIds': disabledEnterpriseIds, // 传递禁用的ID列表
        'onBeforeSelect': (Map<String, dynamic> item) async {
          // 选择前检查企业是否被其他监管所认领
          final enterpriseId = item['id'] as int;
          final enterpriseName = item['name'] as String;


          try {
            final claimedOrgs = await _enterpriseRepository
                .checkEnterpriseClaimedByOthers(enterpriseId: enterpriseId);

            if (claimedOrgs.isNotEmpty) {
              // 已被其他监管所认领，显示确认对话框
              final org = claimedOrgs.first;
              final orgName = org['name'] as String;
              final orgPhone = org['phone'] as String;


              // 显示确认对话框
              final confirmed = await _showClaimConfirmDialog(
                enterpriseName: enterpriseName,
                orgName: orgName,
                orgPhone: orgPhone,
              );

              return confirmed;
            }

            // 未被认领，可以直接选择
            return true;
          } catch (e, stackTrace) {
            AppLogger.e('检查企业认领状态失败: $e', error: e, stackTrace: stackTrace);
            // 出错时允许选择
            return true;
          }
        },
        'onSearch': (String keyword, int pageNum, int pageSize) async {

          final result = await _enterpriseRepository.getEnterpriseList(
            pageNum: pageNum,
            pageSize: pageSize,
            name: keyword.isEmpty ? null : keyword,
          );


          return {
            'list': result.list
                .map((e) => {'id': e.id, 'name': e.name})
                .toList(),
            'total': result.total,
          };
        },
        'onConfirm': (List<Map<String, dynamic>> selected) async {

          // 获取分页选择器返回的所有选中ID（包括跨页面的）
          final returnedIds = selected.map((e) => e['id'] as int).toSet();

          // 获取当前已选企业的ID集合
          final currentIds = selectedEnterprises.map((e) => e.id).toSet();

          // 找出需要新增的企业ID（在返回列表中但不在当前已选中）
          final idsToAdd = returnedIds.difference(currentIds);

          // 找出需要删除的企业ID（在当前已选中但不在返回列表中）
          final idsToRemove = currentIds.difference(returnedIds);

          // 保留未被删除的企业
          final remainingEnterprises = selectedEnterprises
              .where((e) => !idsToRemove.contains(e.id))
              .toList();

          // 获取新增企业的详情
          final newEnterprises = <SupplierModel>[];
          for (final id in idsToAdd) {
            try {
              final enterprise = await _enterpriseRepository
                  .getEnterpriseDetail(id);
              newEnterprises.add(enterprise);
            } catch (e, stackTrace) {
              AppLogger.e('获取企业详情失败: id=$id, error=$e', error: e, stackTrace: stackTrace);
            }
          }

          // 合并：保留的 + 新增的
          selectedEnterprises.value = [
            ...remainingEnterprises,
            ...newEnterprises,
          ];

          // 同步更新过滤列表
          _filterEnterprises();

        },
      },
    );
  }

  /// 移除已选企业
  void removeEnterprise(int index) {
    selectedEnterprises.removeAt(index);
    // 同步更新过滤列表
    _filterEnterprises();
  }

  /// 提交认领
  Future<void> handleSubmit() async {

    // 验证
    if (selectedOrganizations.isEmpty) {
      ToastUtil.warning('请选择组织机构');
      return;
    }

    if (selectedEnterprises.isEmpty) {
      ToastUtil.warning('请选择要认领的企业');
      return;
    }


    try {
      isSubmitting.value = true;

      // 获取组织机构ID（取第一个选中的）
      final orgId = selectedOrganizations.first['id'] as int;

      // 获取企业ID列表
      final enterpriseIds = selectedEnterprises
          .map((e) => e.id)
          .whereType<int>()
          .toList();


      // 调用批量认领接口
      await _enterpriseRepository.batchClaimEnterprises(
        orgId: orgId,
        enterpriseIds: enterpriseIds,
      );

      ToastUtil.success('认领成功');

      // 延迟一下再返回，确保提示显示
      await Future.delayed(const Duration(milliseconds: 800));

      // 返回企业档案页面
      Get.offAllNamed(Routes.ENTERPRISE_ARCHIVE);
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e, stackTrace) {
      AppLogger.e('认领失败: $e', error: e, stackTrace: stackTrace);
      ToastUtil.error('认领失败，请稍后重试');
    } finally {
      isSubmitting.value = false;
    }
  }

  /// 显示企业认领确认对话框
  Future<bool> _showClaimConfirmDialog({
    required String enterpriseName,
    required String orgName,
    required String orgPhone,
  }) async {
    final completer = Completer<bool>();
    final dialogContext = Get.context!;

    BrnDialogManager.showConfirmDialog(
      dialogContext,
      title: '提示',
      message: '该企业已被$orgName认领，联系电话$orgPhone，是否继续选择？',
      cancel: '取消',
      confirm: '继续选择',
      onConfirm: () {
        Navigator.of(dialogContext, rootNavigator: true).pop();
        completer.complete(true);
      },
      onCancel: () {
        Navigator.of(dialogContext, rootNavigator: true).pop();
        completer.complete(false);
      },
    );

    return completer.future;
  }
}
