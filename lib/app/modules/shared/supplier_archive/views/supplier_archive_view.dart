import 'package:food_app/app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../../../../controllers/auth_controller.dart';
import '../controllers/supplier_archive_controller.dart';

class SupplierArchiveView extends GetView<SupplierArchiveController> {
  const SupplierArchiveView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: CommonAppBar(
        title: '供应商档案',
        actions: [
          // 只有企业侧用户才显示新增按钮
          if (authController.isBusiness)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                final result = await Get.toNamed('/shared/supplier-add');
                if (result == true) {
                  await controller.fetchSupplierList(isRefresh: true);
                }
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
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
                  enableAutoSearch: true, // 启用自动搜索
                  onSearch: (text) {
                    controller.autoSearch(text); // 使用 Mixin 的 autoSearch 方法
                  },
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(
                left: AppConstants.spacingMedium,
                top: AppConstants.spacingMedium,
                bottom: AppConstants.spacingSmall,
              ),
              child: SectionTitle(title: '供应商列表'),
            ),
            Expanded(
              child: Obx(() {
                return CommonListView(
                  itemCount: controller.supplierList.length,
                  isLoading: controller.isLoading.value,
                  isLoadingMore: controller.isLoadingMore.value,
                  hasMore: controller.hasMore.value,
                  isEmpty: controller.supplierList.isEmpty,
                  emptyText: '暂无供应商数据',
                  onRefresh: () =>
                      controller.fetchSupplierList(isRefresh: true),
                  onLoadMore: () => controller.loadMore(),
                  itemBuilder: (context, index) {
                    final supplier = controller.supplierList[index];
                    return CommonCard(
                      title: supplier.name,
                      onTap: () async {
                        final result = await Get.toNamed(
                          '/shared/supplier-detail',
                          arguments: supplier.id,
                        );
                        if (result == true) {
                          await controller.fetchSupplierList(isRefresh: true);
                        }
                      },
                      content: Column(
                        children: [
                          _buildInfoItem(
                            '统一社会信用代码',
                            supplier.creditCode ?? '-',
                          ),
                          _buildInfoItem(
                            '联系人',
                            supplier.legalPersonName ?? '-',
                          ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '地址:',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF999999),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppConstants.spacingSmall,
                                      ),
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
