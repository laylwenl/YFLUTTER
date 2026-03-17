import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../controllers/supplier_detail_controller.dart';
import '../widgets/supplier_info_tab.dart';
import '../widgets/supplier_food_tab.dart';

class SupplierDetailView extends GetView<SupplierDetailController> {
  SupplierDetailView({super.key});

  final GlobalKey _actionKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    print('供应商详情页视图: readOnly=${controller.readOnly}');
    return PopScope(
      canPop: false, // 禁止直接返回
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // 用户尝试返回，手动处理
          print(
            '供应商详情页: 用户尝试返回 (系统返回), needRefreshList=${controller.needRefreshList}',
          );
          Get.back(result: controller.needRefreshList);
        }
      },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: CommonAppBar(
            title: '供应商详情',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                // 返回时传递刷新标志
                print(
                  '供应商详情页: 返回列表页, needRefreshList=${controller.needRefreshList}',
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
                          onItemTap: (index, item) async {
                            if (index == 0) {
                              // 修改
                              print('供应商详情页: 跳转到编辑页');
                              final result = await Get.toNamed(
                                '/shared/supplier-add',
                                arguments: controller.supplierId,
                              );
                              print('供应商详情页: 从编辑页返回, result=$result');
                              // 如果从编辑页返回，刷新数据并标记需要刷新列表
                              if (result == true) {
                                await controller.fetchSupplierDetail();
                                controller.needRefreshList = true;
                                print(
                                  '供应商详情页: 已刷新详情数据, needRefreshList=${controller.needRefreshList}',
                                );
                              }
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
            bottom: const TabBar(
              labelColor: Color(0xFF3C6FD1),
              unselectedLabelColor: Color(0xFF666666),
              indicatorColor: Color(0xFF3C6FD1),
              indicatorWeight: 3,
              tabs: [
                Tab(text: '供应商信息'),
                Tab(text: '供应食材'),
              ],
            ),
          ),
          body: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.supplierDetail.value == null) {
              return const Center(child: CommonEmptyState(title: '暂无数据'));
            }

            return TabBarView(
              children: [
                SupplierInfoTab(supplier: controller.supplierDetail.value!),
                SupplierFoodTab(supplierId: controller.supplierId),
              ],
            );
          }),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    BrnDialogManager.showConfirmDialog(
      context,
      title: '删除确认',
      message: '确定要删除该供应商吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () {
        Navigator.of(context, rootNavigator: true).pop();
        controller.deleteSupplier();
      },
      onCancel: () {
        Navigator.of(context, rootNavigator: true).pop();
      },
    );
  }
}
