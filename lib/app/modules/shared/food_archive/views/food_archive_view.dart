import 'package:food_app/app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../routes/app_pages.dart';
import '../controllers/food_archive_controller.dart';

class FoodArchiveView extends GetView<FoodArchiveController> {
  const FoodArchiveView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.fetchFoodList(isRefresh: true);
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: '食品档案',
          actions: [
            // 只有企业侧用户才显示新增按钮
            if (authController.isBusiness)
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () async {
                  final result = await Get.toNamed('/shared/food-add');
                  if (result == true) {
                    controller.fetchFoodList(isRefresh: true);
                  }
                },
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Search bar
              Container(
                color: const Color(0xFFEFF2F9),
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: AppConstants.spacingMedium,
                    top: AppConstants.spacingMedium,
                    left: AppConstants.spacingMedium,
                  ),
                  child: CommonSearchBar(
                    hintText: '请输入食品名称',
                    backgroundColor: Colors.white,
                    actionBackgroundColor: const Color(0xFF3C9CFF),
                    actionTextColor: Colors.white,
                    iconColor: const Color(0xFF999999),
                    textColor: const Color(0xFF333333),
                    hintTextColor: const Color(0xFF999999),
                    enableAutoSearch: true, // 启用自动搜索
                    onSearch: (text) {
                      controller.autoSearch(text); // 使用 Mixin 的 autoSearch 方法
                    },
                  ),
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 12, bottom: 8),
                child: SectionTitle(title: '食品列表'),
              ),
              // List
              Expanded(
                child: Obx(() {
                  return CommonListView(
                    itemCount: controller.foodList.length,
                    isLoading: controller.isLoading.value,
                    isLoadingMore: controller.isLoadingMore.value,
                    hasMore: controller.hasMore.value,
                    isEmpty: controller.foodList.isEmpty,
                    emptyText: '暂无食品数据',
                    onRefresh: () => controller.fetchFoodList(isRefresh: true),
                    onLoadMore: () => controller.loadMore(),
                    itemBuilder: (context, index) {
                      final food = controller.foodList[index];

                      // 判断是否显示进货台账按钮
                      // 条件：enterpriseType == 3
                      final showPurchaseLedgerBtn =
                          authController.enterpriseType == '3';

                      return CommonCard(
                        title: food.foodName,
                        onTap: () async {
                          final result = await Get.toNamed(
                            '/shared/food-detail',
                            arguments: food.id,
                          );
                          // 如果从详情页返回且需要刷新，则刷新列表
                          if (result == true) {
                            controller.fetchFoodList(isRefresh: true);
                          }
                        },
                        headerRight: showPurchaseLedgerBtn
                            ? GestureDetector(
                                onTap: () async {
                                  // 跳转到进货台账新增页面，传递食品信息
                                  await Get.toNamed(
                                    Routes.PURCHASE_ADD,
                                    arguments: {
                                      'fromFoodInfo': true,
                                      'id': food.id,
                                      'foodName': food.foodName,
                                      'foodCode': food.foodCode,
                                      'specifications': food.specifications,
                                      'manufacturer': food.manufacturer,
                                      'batchNumber': food.batchNumber,
                                      'createdAt': food.createdAt,
                                      'expiresAt': food.expiresAt,
                                      'source': food.source,
                                      'supplierId': food.supplierId,
                                    },
                                  );
                                  // 返回后刷新列表
                                  controller.fetchFoodList(isRefresh: true);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3C9CFF),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    '进货台账',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                        content: Column(
                          children: [
                            _buildInfoItem('厂家', food.manufacturer ?? '-'),
                            _buildInfoItem('批次', food.batchNumber ?? '-'),
                            _buildInfoItem('生产日期', food.createdAt ?? '-'),
                            _buildInfoItem('保质期', food.expiresAt ?? '-'),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFF1F6FF)),
      child: Row(
        children: [
          SizedBox(
            width: 65,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
