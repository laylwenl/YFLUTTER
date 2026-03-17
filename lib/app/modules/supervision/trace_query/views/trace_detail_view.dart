import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/trace_detail_controller.dart';

class TraceDetailView extends GetView<TraceDetailController> {
  const TraceDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(title: '追溯详情'),
      body: SafeArea(
        child: Column(
          children: [
            _buildEnterpriseHeader(),
            _buildTabs(),
            Expanded(child: _buildTabContent()),
          ],
        ),
      ),
    );
  }

  /// 构建企业头部信息
  Widget _buildEnterpriseHeader() {
    return Obx(() {
      final detail = controller.enterpriseDetail.value;
      if (detail == null) {
        return Container(
          color: Colors.white,
          padding: EdgeInsets.all(AppConstants.spacingMedium),
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      return Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                SizedBox(height: AppConstants.spacingSmall),
                Text(
                  detail.businessAddress ?? '地址加载中...',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: const Color(0xFFE8E8E8)),
        ],
      );
    });
  }

  /// 构建Tab标签
  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: controller.tabController,
        labelColor: const Color(0xFF3C9CFF),
        unselectedLabelColor: const Color(0xFF666666),
        indicatorColor: const Color(0xFF3C9CFF),
        labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.normal,
        ),
        tabs: const [
          Tab(text: '供应商信息'),
          Tab(text: '食品信息'),
        ],
      ),
    );
  }

  /// 构建Tab内容
  Widget _buildTabContent() {
    return TabBarView(
      controller: controller.tabController,
      children: [_buildSupplierTab(), _buildFoodTab()],
    );
  }

  /// 构建供应商Tab
  Widget _buildSupplierTab() {
    return Obx(() {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppConstants.spacingMedium),
        child: CommonListView(
          itemCount: controller.supplierList.length,
          isLoading: controller.isLoadingSuppliers.value,
          isLoadingMore: false,
          hasMore: false,
          isEmpty: controller.supplierList.isEmpty,
          emptyText: '暂无供应商数据',
          onRefresh: () => controller.fetchSupplierList(),
          onLoadMore: () {},
          itemBuilder: (context, index) {
            final supplier = controller.supplierList[index];
            return CommonCard(
              title: supplier.name,
              onTap: () => controller.viewSupplierDetail(supplier),
              headerRight: GestureDetector(
                onTap: () => controller.handleSupplierTrace(supplier),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3C9CFF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '追溯',
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ),
              ),
              content: Column(
                children: [
                  _buildInfoItem('统一社会信用代码', supplier.creditCode ?? '-'),
                  _buildInfoItem('联系人', supplier.legalPersonName ?? '-'),
                  _buildInfoItem('联系电话', supplier.contactNumber ?? '-'),
                ],
              ),
              footer:
                  supplier.businessAddress != null &&
                      supplier.businessAddress!.isNotEmpty
                  ? Column(
                      children: [
                        Container(
                          height: 1,
                          color: const Color(0xFFE8E8E8),
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppConstants.spacingMedium,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(
                            AppConstants.spacingMedium,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '地址:',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF999999),
                                ),
                              ),
                              const SizedBox(width: AppConstants.spacingSmall),
                              Expanded(
                                child: Text(
                                  supplier.businessAddress!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : null,
            );
          },
        ),
      );
    });
  }

  /// 构建食品Tab
  Widget _buildFoodTab() {
    return Obx(() {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppConstants.spacingMedium),
        child: CommonListView(
          itemCount: controller.foodList.length,
          isLoading: controller.isLoadingFoods.value,
          isLoadingMore: controller.isLoadingFoods.value,
          hasMore: controller.hasMoreFoods.value,
          isEmpty: controller.foodList.isEmpty,
          emptyText: '暂无食品信息',
          onRefresh: () => controller.fetchFoodList(),
          onLoadMore: () => controller.loadMoreFoods(),
          itemBuilder: (context, index) {
            final food = controller.foodList[index];
            return CommonCard(
              title: food.foodName,
              onTap: () => controller.viewFoodDetail(food),
              headerRight: GestureDetector(
                onTap: () => controller.handleFoodTrace(food),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3C9CFF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '追溯',
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ),
              ),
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
      );
    });
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: AppConstants.spacingXSmall + 2,
      ),
      decoration: const BoxDecoration(color: Color(0xFFF1F6FF)),
      child: Row(
        children: [
          SizedBox(
            width: 130,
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
