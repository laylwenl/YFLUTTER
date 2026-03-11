import 'package:cloud_coding_archiving/app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../controllers/food_archive_controller.dart';

class FoodArchiveView extends GetView<FoodArchiveController> {
  const FoodArchiveView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          // 返回时刷新列表
          controller.fetchFoodList(isRefresh: true);
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: '食品档案',
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final result = await Get.toNamed('/shared/food-add');
                // 如果返回 true,表示需要刷新列表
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
                    onSearch: (text) {
                      controller.searchFood(text);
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
                      print(
                        '列表: 食品 index=$index, id=${food.id}, name=${food.foodName}',
                      );
                      return CommonCard(
                        title: food.foodName,
                        onTap: () {
                          print(
                            '列表: 点击食品，id=${food.id}, name=${food.foodName}',
                          );
                          Get.toNamed(
                            '/shared/food-detail',
                            arguments: food.id,
                          );
                        },
                        content: Column(
                          children: [
                            _buildInfoItem('厂家', food.manufacturer ?? '-'),
                            _buildInfoItem('批次', food.batchNumber ?? '-'),
                            _buildInfoItem(
                              '生产日期',
                              _formatProductionDate(
                                food.createdAt,
                                food.expiresAt,
                              ),
                            ),
                            _buildInfoItem('保质期', food.shelfLife ?? '-'),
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

  String _formatProductionDate(String? createdAt, String? expiresAt) {
    if (createdAt == null || createdAt.isEmpty) {
      return '-';
    }
    if (expiresAt == null || expiresAt.isEmpty) {
      return '$createdAt 至 无固定期限';
    }
    return '$createdAt 至 $expiresAt';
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
