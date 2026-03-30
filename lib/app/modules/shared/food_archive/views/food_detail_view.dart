import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../../../../core/constants/app_constants.dart';
import '../controllers/food_detail_controller.dart';

class FoodDetailView extends GetView<FoodDetailController> {
  FoodDetailView({super.key});

  final GlobalKey _actionKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 禁止直接返回
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // 用户尝试返回，手动处理
          Get.back(result: controller.needRefreshList);
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: '食品详情',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              // 返回时传递刷新标志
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
                      final food = controller.foodDetail.value;
                      final canDelete = food?.canOperate ?? true;
                      final items = canDelete ? ['修改', '删除'] : ['修改'];

                      CommonPopupMenu.show(
                        context: context,
                        anchorKey: _actionKey,
                        items: items,
                        onItemTap: (index, item) {
                          if (item == '修改') {
                            // 修改
                            _handleEdit();
                          } else if (item == '删除') {
                            // 删除
                            _showDeleteDialog(context);
                          }
                        },
                        offsetY: -40,
                      );
                    },
                  ),
                ],
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final food = controller.foodDetail.value;
          if (food == null) {
            return const Center(child: CommonEmptyState(title: '暂无数据'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              children: [
                _buildInfoSection(food),
                // 供应商模块
                if (food.supplierList != null &&
                    food.supplierList!.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingMedium),
                  _buildSupplierSection(food),
                ],
                // 合作企业模块
                if (food.enterpriseList != null &&
                    food.enterpriseList!.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingMedium),
                  _buildCooperativeEnterprises(food),
                ],
                // 检验报告模块
                if (food.inspectionReportUrl != null &&
                    food.inspectionReportUrl!.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingMedium),
                  _buildInspectionReportSection(food),
                ],
                // 附件模块
                if (food.attachments != null &&
                    food.attachments!.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingMedium),
                  _buildAttachmentsSection(food),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }

  Future<void> _handleEdit() async {
    final result = await Get.toNamed(
      '/shared/food-add',
      arguments: controller.foodId,
    );

    // 如果从编辑页返回，刷新数据并标记需要刷新列表
    if (result == true) {
      await controller.fetchFoodDetail();
      controller.needRefreshList = true;
    }
  }

  void _showDeleteDialog(BuildContext context) {
    BrnDialogManager.showConfirmDialog(
      context,
      title: '删除确认',
      message: '确定要删除该食品吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () {
        Navigator.of(context, rootNavigator: true).pop();
        controller.deleteFood();
      },
      onCancel: () {
        Navigator.of(context, rootNavigator: true).pop();
      },
    );
  }

  Widget _buildInfoSection(food) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: SectionTitle(title: '基本信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              children: [
                _buildInfoRow('食品名称', food.foodName ?? '-'),
                _buildInfoRow('生产厂家', food.manufacturer ?? '-'),
                _buildInfoRow('生产批次', food.batchNumber ?? '-'),
                _buildInfoRow('生产日期', food.createdAt ?? '-'),
                Obx(
                  () => _buildInfoRow(
                    '类别',
                    controller.getCategoryLabel(food.category),
                  ),
                ),
                Obx(
                  () => _buildInfoRow(
                    '食品来源',
                    controller.getSourceLabel(food.source),
                  ),
                ),
                if (food.expiresAt != null && food.expiresAt!.isNotEmpty)
                  _buildInfoRow('过期日期', food.expiresAt!),
                _buildInfoRow('规格', food.specifications ?? '-'),
                if (food.inspectionReportNo != null &&
                    food.inspectionReportNo!.isNotEmpty)
                  _buildInfoRow('检验报告编号', food.inspectionReportNo!),
                _buildInfoRow('是否清真', food.isHalal == true ? '是' : '否'),
                if (food.ingredients != null && food.ingredients!.isNotEmpty)
                  _buildInfoRow('配料表', food.ingredients!, isLast: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMedium),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: Color(0xFFF1F6FF), width: 1),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCooperativeEnterprises(food) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: SectionTitle(title: '合作企业', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMedium,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: (food.enterpriseList as List).asMap().entries.map((
                entry,
              ) {
                final isLast =
                    entry.key == (food.enterpriseList as List).length - 1;
                final enterprise = entry.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppConstants.spacingMedium,
                      ),
                      child: Text(
                        enterprise.name ?? '-',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ),
                    if (!isLast)
                      const Divider(height: 1, color: Color(0xFFF1F6FF)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionReportSection(food) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: SectionTitle(title: '检验报告', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: GestureDetector(
              onTap: () {
                // 单张图片预览
                Get.to(
                  () => ImagePreview(imageUrl: food.inspectionReportUrl ?? ''),
                );
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  border: Border.all(color: const Color(0xFFE5E5E5)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  child: Image.network(
                    food.inspectionReportUrl ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.image),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsSection(food) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: SectionTitle(title: '附件', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Wrap(
              spacing: AppConstants.spacingMedium,
              runSpacing: AppConstants.spacingMedium,
              children: (food.attachments as List).asMap().entries.map((entry) {
                final index = entry.key;
                final attachment = entry.value;
                final fileUrl = attachment is Map
                    ? attachment['fileUrl'] as String?
                    : attachment.fileUrl;
                return GestureDetector(
                  onTap: () {
                    // 多张图片预览
                    final imageUrls = (food.attachments as List)
                        .map(
                          (a) =>
                              (a is Map
                                  ? a['fileUrl'] as String?
                                  : a.fileUrl) ??
                              '',
                        )
                        .where((url) => url.isNotEmpty)
                        .toList()
                        .cast<String>();
                    Get.to(
                      () => ImageGalleryPreview(
                        imageUrls: imageUrls,
                        initialIndex: index,
                      ),
                    );
                  },
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall,
                      ),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall,
                      ),
                      child: Image.network(
                        fileUrl ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const Icon(Icons.image),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierSection(food) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: SectionTitle(title: '供应商', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMedium,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: (food.supplierList as List).asMap().entries.map((
                entry,
              ) {
                final isLast =
                    entry.key == (food.supplierList as List).length - 1;
                final supplier = entry.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppConstants.spacingSmall,
                      ),
                      child: Text(
                        supplier.name ?? '-',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ),
                    if (!isLast)
                      const Divider(height: 1, color: Color(0xFFF1F6FF)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
