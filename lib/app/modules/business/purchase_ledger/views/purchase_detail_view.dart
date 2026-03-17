import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/purchase_detail_controller.dart';

/// 进货台账详情页面
class PurchaseDetailView extends GetView<PurchaseDetailController> {
  PurchaseDetailView({super.key});

  final GlobalKey _actionKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        controller.backWithRefresh();
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: '进货台账详情',
          onLeadingPressed: () => controller.backWithRefresh(),
          actions: [
            IconButton(
              key: _actionKey,
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                CommonPopupMenu.show(
                  context: context,
                  anchorKey: _actionKey,
                  items: ['修改', '删除'],
                  onItemTap: (index, item) {
                    if (item == '修改') {
                      controller.editPurchase();
                    } else if (item == '删除') {
                      controller.showDeleteDialog();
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

          final purchase = controller.purchaseDetail.value;
          if (purchase == null) {
            return const Center(child: Text('暂无数据'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 进货台账详情
                _buildSection(
                  title: '进货台账详情',
                  children: [
                    _buildInfoRow('采购日期', purchase.purchaseDate),
                    _buildInfoRow('供应商名称', purchase.supplierName),
                    _buildInfoRow('供应商电话', purchase.supplierPhone),
                    Obx(
                      () => _buildInfoRow(
                        '采购凭证类型',
                        controller.voucherTypeLabel.value,
                      ),
                    ),
                    _buildInfoRow('采购凭证编号', purchase.voucherNumber),
                    _buildInfoRow('食品名称', purchase.foodName),
                    _buildInfoRow('规格型号', purchase.specification),
                    _buildInfoRow('生产厂家', purchase.manufacturer),
                    _buildInfoRow('生产批号', purchase.batchNumber),
                    _buildInfoRow('生产日期', purchase.productionDate),
                    _buildInfoRow('保质期至', purchase.expiryDate),
                    _buildInfoRow('采购数量', '${purchase.quantity ?? '-'}'),
                    _buildInfoRow('单位', purchase.unit),
                    _buildInfoRow('验收人', purchase.inspector),
                    _buildInfoRow(
                      '验收结果',
                      _getInspectionResultText(purchase.inspectionReport),
                    ),
                    _buildInfoRow('存储条件', purchase.storageConditions),
                  ],
                ),
                // 相关图片
                if (purchase.attachments != null &&
                    purchase.attachments!.isNotEmpty)
                  _buildSection(
                    title: '相关图片',
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppConstants.spacingMedium),
                        child: Wrap(
                          spacing: AppConstants.spacingSmall,
                          runSpacing: AppConstants.spacingSmall,
                          children: purchase.attachments!.asMap().entries.map((
                            entry,
                          ) {
                            final index = entry.key;
                            final attachment = entry.value;
                            return GestureDetector(
                              onTap: () {
                                final imageUrls = purchase.attachments!
                                    .map((a) => a.fileUrl)
                                    .toList();
                                Get.to(
                                  () => ImageGalleryPreview(
                                    imageUrls: imageUrls,
                                    initialIndex: index,
                                  ),
                                );
                              },
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusSmall - 2,
                                  ),
                                  color: const Color(0xFFF5F5F5),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusSmall - 2,
                                  ),
                                  child: Image.network(
                                    attachment.fileUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (c, e, s) =>
                                        const Icon(Icons.image),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                SizedBox(
                  height: MediaQuery.of(context).padding.bottom > 0
                      ? MediaQuery.of(context).padding.bottom
                      : 10,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppConstants.spacingMedium,
              top: AppConstants.spacingMedium,
              bottom: AppConstants.spacingXSmall,
            ),
            child: SectionTitle(title: title),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMedium,
              vertical: AppConstants.spacingXSmall,
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  String _getInspectionResultText(String? value) {
    if (value == null || value.isEmpty) return '-';
    if (value == '1') return '合格';
    if (value == '0') return '不合格';
    return value;
  }

  Widget _buildInfoRow(String label, String? value, {bool fullWidth = false}) {
    final displayValue = (value == null || value.isEmpty) ? '-' : value;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F6FF), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: fullWidth
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
              textAlign: TextAlign.left,
            ),
          ),
          Expanded(
            child: Text(
              displayValue,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
