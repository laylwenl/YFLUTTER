import 'package:cloud_coding_archiving/app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../../../../modules/dictionary/index.dart';
import '../controllers/enterprise_archive_controller.dart';

class EnterpriseArchiveView extends GetView<EnterpriseArchiveController> {
  const EnterpriseArchiveView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.fetchEnterpriseList(isRefresh: true);
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(title: '企业档案'),
        body: SafeArea(
          child: Column(
            children: [
              _buildSearchAndFilterSection(context),
              Padding(
                padding: EdgeInsets.only(
                  left: AppConstants.spacingMedium,
                  top: AppConstants.spacingMedium,
                ),
                child: SectionTitle(title: '企业列表'),
              ),
              Expanded(
                child: Obx(() {
                  return CommonListView(
                    itemCount: controller.enterpriseList.length,
                    isLoading: controller.isLoading.value,
                    isLoadingMore: controller.isLoadingMore.value,
                    hasMore: controller.hasMore.value,
                    isEmpty: controller.enterpriseList.isEmpty,
                    emptyText: '暂无企业数据',
                    onRefresh: () =>
                        controller.fetchEnterpriseList(isRefresh: true),
                    onLoadMore: () => controller.loadMore(),
                    itemBuilder: (context, index) {
                      final enterprise = controller.enterpriseList[index];
                      return CommonCard(
                        title: enterprise.name,
                        onTap: () {
                          Get.toNamed(
                            '/supervision/enterprise-detail',
                            arguments: enterprise.id,
                          );
                        },
                        content: Column(
                          children: [
                            _buildInfoItem(
                              '许可证编号',
                              enterprise.licenseNumber ?? '-',
                            ),
                            _buildInfoItem(
                              '证件有效期',
                              enterprise.licenseExpireDate ?? '-',
                            ),
                            _buildInfoItem(
                              '经营状态',
                              enterprise.enterpriseStatus ?? '-',
                            ),
                          ],
                        ),
                        footer:
                            enterprise.businessAddress != null &&
                                enterprise.businessAddress!.isNotEmpty
                            ? Padding(
                                padding: EdgeInsets.only(
                                  left: AppConstants.spacingMedium,
                                  bottom: AppConstants.spacingSmall,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '地址: ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF999999),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        enterprise.businessAddress!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF666666),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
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
      ),
    );
  }

  Widget _buildSearchAndFilterSection(BuildContext context) {
    final dictController = Get.find<DictionaryController>();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: Row(
        children: [
          // 搜索框
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                onSubmitted: (value) {
                  controller.searchEnterprise(value);
                },
                decoration: const InputDecoration(
                  hintText: '搜索企业名称',
                  hintStyle: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                  prefixIcon: Icon(Icons.search, color: Color(0xFF999999)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: AppConstants.spacingMedium),
          // 筛选按钮
          FutureBuilder<List<Map<String, dynamic>>>(
            future: dictController.getDictionaryOptionsMap(
              DictionaryTypes.enterpriseStatus,
            ),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SizedBox.shrink();
              }

              final options = snapshot.data!;
              return _buildFilterButton(options);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(List<Map<String, dynamic>> options) {
    return Obx(() {
      final hasFilter = controller.selectedStatus.value != null;

      return GestureDetector(
        onTap: () => _showStatusPicker(options),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(
                Icons.filter_list,
                color: hasFilter
                    ? const Color(0xFF3C9CFF)
                    : const Color(0xFF666666),
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '筛选',
                style: TextStyle(
                  fontSize: 14,
                  color: hasFilter
                      ? const Color(0xFF3C9CFF)
                      : const Color(0xFF666666),
                ),
              ),
              if (hasFilter)
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF4D4F),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  void _showStatusPicker(List<Map<String, dynamic>> options) {
    // 添加"全部"选项
    final allOptions = [
      {'label': '全部', 'value': null},
      ...options,
    ];

    CommonSinglePicker.show(
      context: Get.context!,
      title: '选择企业状态',
      options: allOptions,
      selectedValue: controller.selectedStatus.value,
      onConfirm: (value) {
        controller.filterByStatus(value?.toString());
      },
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.spacingXSmall,
        vertical: AppConstants.spacingXSmall,
      ),
      decoration: BoxDecoration(color: const Color(0xFFF1F6FF)),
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
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
