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
    return Scaffold(
      appBar: CommonAppBar(
        title: '食品详情',
        actions: controller.readOnly
            ? null
            : [
                IconButton(
                  key: _actionKey,
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {
                    CommonPopupMenu.show(
                      context: context,
                      anchorKey: _actionKey,
                      items: ['修改', '删除'],
                      onItemTap: (index, item) {
                        if (index == 0) {
                          // 修改
                          Get.toNamed(
                            '/shared/food-add',
                            arguments: controller.foodId,
                          );
                        } else if (index == 1) {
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
          padding: EdgeInsets.all(AppConstants.spacingMedium),
          child: Column(
            children: [
              _buildInfoSection(food),
              if (food.attachments != null && food.attachments!.isNotEmpty) ...[
                SizedBox(height: AppConstants.spacingMedium),
                _buildAttachmentsSection(food),
              ],
            ],
          ),
        );
      }),
    );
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
          Padding(
            padding: EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '基本信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: EdgeInsets.all(AppConstants.spacingLarge),
            child: Column(
              children: [
                _buildInfoRow('食品名称', food.foodName ?? '-'),
                _buildInfoRow('生产厂家', food.manufacturer ?? '-'),
                _buildInfoRow('生产批次', food.batchNumber ?? '-'),
                _buildInfoRow('生产日期', food.createdAt ?? '-'),
                _buildInfoRow('类别', _getCategoryLabel(food.category)),
                _buildInfoRow('食品来源', _getSourceLabel(food.source)),
                if (food.supplierName != null && food.supplierName!.isNotEmpty)
                  _buildInfoRow('供应商', food.supplierName!),
                if (food.expiresAt != null && food.expiresAt!.isNotEmpty)
                  _buildInfoRow('过期日期', food.expiresAt!),
                if (food.specification != null &&
                    food.specification!.isNotEmpty)
                  _buildInfoRow('规格', food.specification!),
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
      padding: EdgeInsets.symmetric(vertical: AppConstants.spacingSmall),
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
          Padding(
            padding: EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '附件', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: EdgeInsets.all(AppConstants.spacingLarge),
            child: Wrap(
              spacing: AppConstants.spacingSmall,
              runSpacing: AppConstants.spacingSmall,
              children: (food.attachments as List).map((attachment) {
                return GestureDetector(
                  onTap: () {
                    // 预览图片
                    Get.toNamed(
                      '/image-preview',
                      arguments: {'imageUrl': attachment['fileUrl']},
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
                        attachment['fileUrl'] ?? '',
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

  String _getCategoryLabel(String? category) {
    const categoryMap = {
      '01': '粮食加工品',
      '02': '食用油、油脂及其制品',
      '03': '调味品',
      '04': '肉制品',
      '05': '乳制品',
      '06': '饮料',
      '07': '方便食品',
      '08': '饼干',
      '09': '罐头',
      '10': '冷冻饮品',
      '11': '速冻食品',
      '12': '薯类和膨化食品',
      '13': '糖果制品',
      '14': '茶叶及相关制品',
      '15': '酒类',
      '16': '蔬菜制品',
      '17': '水果制品',
      '18': '炒货食品及坚果制品',
      '19': '蛋制品',
      '20': '可可及焙烤咖啡产品',
      '21': '食糖',
      '22': '水产制品',
      '23': '淀粉及淀粉制品',
      '24': '糕点',
      '25': '豆制品',
      '26': '蜂产品',
      '27': '保健食品',
      '28': '特殊医学用途配方食品',
      '29': '婴幼儿配方食品',
      '30': '特殊膳食食品',
      '31': '其他食品',
    };
    return categoryMap[category] ?? '-';
  }

  String _getSourceLabel(String? source) {
    const sourceMap = {'1': '自产', '2': '供应商'};
    return sourceMap[source] ?? '-';
  }
}
