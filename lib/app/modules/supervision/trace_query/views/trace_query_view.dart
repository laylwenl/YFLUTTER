import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/trace_query_controller.dart';

class TraceQueryView extends GetView<TraceQueryController> {
  const TraceQueryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(title: '追溯查询'),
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
                  hintText: '请输入企业名称',
                  backgroundColor: Colors.white,
                  actionBackgroundColor: const Color(0xFF3C9CFF),
                  actionTextColor: Colors.white,
                  iconColor: const Color(0xFF999999),
                  textColor: const Color(0xFF333333),
                  hintTextColor: const Color(0xFF999999),
                  enableAutoSearch: true,
                  debounceMilliseconds: 500,
                  onChange: (text) {
                    controller.searchKeyword.value = text;
                  },
                  onSearch: (text) {
                    controller.handleSearch(text);
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                left: AppConstants.spacingMedium,
                top: AppConstants.spacingMedium,
              ),
              child: SectionTitle(title: '追溯查询'),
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
                      onTap: () => controller.viewEnterpriseDetail(enterprise),
                      headerRight: GestureDetector(
                        onTap: () => controller.handleTraceClick(enterprise),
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
                          _buildInfoItem(
                            '法人代表',
                            enterprise.legalPersonName ?? '-',
                          ),
                          _buildInfoItem(
                            '联系电话',
                            enterprise.contactNumber ?? '-',
                          ),
                        ],
                      ),
                      footer:
                          enterprise.businessAddress != null &&
                              enterprise.businessAddress!.isNotEmpty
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
                                          enterprise.businessAddress!,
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
      padding: EdgeInsets.symmetric(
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
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
