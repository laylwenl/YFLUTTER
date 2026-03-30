import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/supplier_foods_controller.dart';

class SupplierFoodsView extends GetView<SupplierFoodsController> {
  const SupplierFoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        appBar: CommonAppBar(title: '${controller.supplierName.value}的食品'),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMedium),
            child: CommonListView(
              itemCount: controller.foodList.length,
              isLoading: controller.isLoading.value,
              isLoadingMore: controller.isLoadingMore.value,
              hasMore: controller.hasMore.value,
              isEmpty: controller.foodList.isEmpty,
              emptyText: '暂无食品信息',
              onRefresh: () => controller.fetchFoodList(),
              onLoadMore: () => controller.loadMore(),
              itemBuilder: (context, index) {
                final food = controller.foodList[index];
                return CommonCard(
                  title: food.foodName,
                  onTap: () => controller.handleFoodTrace(food),
                  content: Column(
                    children: [
                      _buildInfoItem('生产厂家', food.manufacturer ?? '-'),
                      _buildInfoItem('批次号', food.batchNumber ?? '-'),
                      _buildInfoItem('生产日期', food.createdAt ?? '-'),
                      _buildInfoItem('过期日期', food.expiresAt ?? '-'),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
    });
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: AppConstants.spacingXSmall + 2,
      ),
      decoration: const BoxDecoration(color: Color(0xFFF1F6FF)),
      child: Row(
        children: [
          SizedBox(
            width: 80,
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
