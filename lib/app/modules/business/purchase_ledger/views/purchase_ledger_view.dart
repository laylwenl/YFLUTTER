import 'package:food_app/app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../../../../routes/app_pages.dart';
import '../controllers/purchase_ledger_controller.dart';
import '../controllers/purchase_add_controller.dart';

/// 进货台账列表页面
class PurchaseLedgerView extends GetView<PurchaseLedgerController> {
  const PurchaseLedgerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: '进货台账',
        onLeadingPressed: () {
          Get.offNamed(Routes.BUSINESS_HOME);
        },
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              // 删除控制器，确保下次进入时会重新初始化
              Get.delete<PurchaseAddController>();
              final result = await Get.toNamed('/business/purchase-add');
              if (result == true) {
                controller.fetchPurchaseList(isRefresh: true);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 搜索框
            Container(
              color: const Color(0xFFEFF2F9),
              child: Padding(
                padding: const EdgeInsets.only(
                  right: AppConstants.spacingMedium,
                  top: AppConstants.spacingMedium,
                  left: AppConstants.spacingMedium,
                ),
                child: CommonSearchBar(
                  hintText: '请输入供应商名称',
                  backgroundColor: Colors.white,
                  actionBackgroundColor: const Color(0xFF3C9CFF),
                  actionTextColor: Colors.white,
                  iconColor: const Color(0xFF999999),
                  textColor: const Color(0xFF333333),
                  hintTextColor: const Color(0xFF999999),
                  onSearch: (text) {
                    controller.searchPurchase(text);
                  },
                ),
              ),
            ),
            // 标题
            const Padding(
              padding: EdgeInsets.only(
                left: AppConstants.spacingMedium,
                top: AppConstants.spacingMedium,
              ),
              child: SectionTitle(title: '进货台账列表'),
            ),
            // 列表
            Expanded(
              child: Obx(() {
                return CommonListView(
                  itemCount: controller.purchaseList.length,
                  isLoading: controller.isLoading.value,
                  isLoadingMore: controller.isLoadingMore.value,
                  hasMore: controller.hasMore.value,
                  isEmpty: controller.purchaseList.isEmpty,
                  emptyText: '暂无进货台账数据',
                  onRefresh: () =>
                      controller.fetchPurchaseList(isRefresh: true),
                  onLoadMore: () => controller.loadMore(),
                  itemBuilder: (context, index) {
                    final purchase = controller.purchaseList[index];
                    return CommonCard(
                      title: purchase.purchaseDate ?? '-',
                      onTap: () async {
                        final result = await Get.toNamed(
                          '/business/purchase-detail',
                          arguments: purchase.id,
                        );
                        if (result == true) {
                          controller.fetchPurchaseList(isRefresh: true);
                        }
                      },
                      content: Column(
                        children: [
                          _buildInfoItem('食品名称', purchase.foodName ?? '-'),
                          _buildInfoItem('供应商', purchase.supplierName ?? '-'),
                          _buildInfoItem(
                            '采购数量',
                            '${purchase.quantity ?? 0}${purchase.unit != null ? ' ${purchase.unit}' : ''}',
                          ),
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
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: AppConstants.spacingXSmall,
      ),
      decoration: const BoxDecoration(color: Color(0xFFF1F6FF)),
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
