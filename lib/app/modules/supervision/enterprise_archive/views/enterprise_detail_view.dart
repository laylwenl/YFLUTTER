import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../controllers/enterprise_detail_controller.dart';
import '../widgets/enterprise_info_tab.dart';
import '../widgets/enterprise_supplier_tab.dart';
import '../widgets/enterprise_food_tab.dart';

class EnterpriseDetailView extends GetView<EnterpriseDetailController> {
  EnterpriseDetailView({super.key});

  final GlobalKey _actionKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 禁止直接返回
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // 用户尝试返回，手动处理
          print(
            '详情页: 用户尝试返回 (系统返回), needRefreshList=${controller.needRefreshList}',
          );
          Get.back(result: controller.needRefreshList);
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: '企业档案详情',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              // 返回时传递刷新标志
              print(
                '详情页: 返回列表页, needRefreshList=${controller.needRefreshList}',
              );
              Get.back(result: controller.needRefreshList);
            },
          ),
          actions: controller.readOnly
              ? null
              : [
                  IconButton(
                    key: _actionKey,
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {
                      CommonPopupMenu.show(
                        context: context,
                        anchorKey: _actionKey,
                        items: ['修改', '删除'],
                        onItemTap: (index, item) {
                          if (index == 0) {
                            // 修改
                            _handleEdit();
                          } else if (index == 1) {
                            // 删除
                            _showDeleteDialog(context);
                          }
                        },
                        offsetY: -40,
                      );
                    },
                  ),
                ],
          bottom: TabBar(
            controller: controller.tabController,
            tabs: const [
              Tab(text: '企业信息'),
              Tab(text: '供应商/厂家'),
              Tab(text: '食品信息'),
            ],
            labelColor: const Color(0xFF3C6FD1),
            unselectedLabelColor: const Color(0xFF666666),
            indicatorColor: const Color(0xFF3C6FD1),
            indicatorWeight: 3,
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final enterprise = controller.enterpriseDetail.value;
          if (enterprise == null) {
            return const Center(child: Text('暂无数据'));
          }

          return TabBarView(
            controller: controller.tabController,
            children: [
              EnterpriseInfoTab(enterprise: enterprise),
              EnterpriseSupplierTab(enterpriseId: controller.enterpriseId),
              EnterpriseFoodTab(enterpriseId: controller.enterpriseId),
            ],
          );
        }),
      ),
    );
  }

  void _handleEdit() async {
    print('详情页: 跳转到编辑页');
    final result = await Get.toNamed(
      '/supervision/enterprise-add',
      arguments: {
        'id': controller.enterpriseId,
        'type':
            controller.enterpriseDetail.value?.enterpriseType?.toString() ??
            '1',
      },
    );
    print('详情页: 从编辑页返回, result=$result');
    // 如果从编辑页返回，刷新数据并标记需要刷新列表
    if (result == true) {
      await controller.fetchEnterpriseDetail();
      controller.needRefreshList = true;
      print('详情页: 已刷新详情数据, needRefreshList=${controller.needRefreshList}');
    }
  }

  void _showDeleteDialog(BuildContext context) {
    BrnDialogManager.showConfirmDialog(
      context,
      title: '删除确认',
      message: '确定要删除该企业档案吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () {
        Navigator.of(context, rootNavigator: true).pop();
        controller.deleteEnterprise();
      },
      onCancel: () {
        Navigator.of(context, rootNavigator: true).pop();
      },
    );
  }
}
