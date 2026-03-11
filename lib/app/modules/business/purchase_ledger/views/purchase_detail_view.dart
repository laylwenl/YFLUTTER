import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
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
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          Get.back();
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: '进货台账详情',
          actions: [
            IconButton(
              key: _actionKey,
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                BrnPopupListWindow.showPopListWindow(
                  context,
                  _actionKey,
                  offset: 10,
                  data: ['修改', '删除'],
                  onItemClick: (index, text) {
                    if (index == 0) {
                      controller.editPurchase();
                    } else if (index == 1) {
                      controller.showDeleteDialog();
                    }
                    return true;
                  },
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
                    _buildInfoRow('供应商电话', ''),
                    _buildInfoRow('采购凭证类型', purchase.voucherType),
                    _buildInfoRow('采购凭证编号', purchase.voucherNumber),
                    _buildInfoRow('食品名称', purchase.foodName),
                    _buildInfoRow('规格型号', ''),
                    _buildInfoRow('生产厂家', ''),
                    _buildInfoRow('生产批号', purchase.batchNumber),
                    _buildInfoRow('生产日期', purchase.productionDate),
                    _buildInfoRow('保质期至', purchase.expiryDate),
                    _buildInfoRow('采购数量', '${purchase.quantity ?? '-'}'),
                    _buildInfoRow('单位', purchase.unit),
                    _buildInfoRow('验收人', purchase.inspector),
                    _buildInfoRow('验收结果', purchase.inspectionReport),
                    _buildInfoRow('存储条件', purchase.remark),
                    _buildInfoRow('录入人', ''),
                    _buildInfoRow('录入时间', purchase.createTime),
                  ],
                ),
                // 相关图片
                _buildSection(
                  title: '相关图片',
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingMedium),
                      child: const Text(
                        '暂无图片',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF999999),
                        ),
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
