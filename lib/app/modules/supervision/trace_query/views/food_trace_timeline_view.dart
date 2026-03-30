import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../../../../data/models/trace_models.dart';
import '../controllers/food_trace_timeline_controller.dart';

class FoodTraceTimelineView extends GetView<FoodTraceTimelineController> {
  const FoodTraceTimelineView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(title: '追溯时间轴'),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final timeline = controller.timeline.value;
          if (timeline == null) {
            return const Center(child: Text('加载失败'));
          }

          return Column(
            children: [
              _buildTabs(),
              Expanded(child: _buildTabContent(timeline)),
            ],
          );
        }),
      ),
    );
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
          Tab(text: '基本信息'),
          Tab(text: '时间轴'),
        ],
      ),
    );
  }

  /// 构建Tab内容
  Widget _buildTabContent(FoodTraceTimeline timeline) {
    return TabBarView(
      controller: controller.tabController,
      children: [_buildBasicInfoTab(timeline), _buildTimelineTab(timeline)],
    );
  }

  /// 构建基本信息Tab
  Widget _buildBasicInfoTab(FoodTraceTimeline timeline) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: _buildFoodHeader(timeline),
    );
  }

  /// 构建时间轴Tab
  Widget _buildTimelineTab(FoodTraceTimeline timeline) {
    if (timeline.nodes.isEmpty) {
      return Center(child: CommonEmptyState.noData(title: '暂无追溯数据'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: _buildTimelineSteps(timeline),
    );
  }

  /// 构建食品头部信息
  Widget _buildFoodHeader(FoodTraceTimeline timeline) {
    final food = timeline.foodInfo;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Text(
              food.foodName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              children: [
                _buildInfoItem('食品编码', food.foodCode ?? '-'),
                _buildInfoItem('规格', food.specifications ?? '-'),
                _buildInfoItem('类别', food.category ?? '-'),
                _buildInfoItem('生产厂家', food.manufacturer ?? '-'),
                _buildInfoItem('产地', food.origin ?? '-'),
                _buildInfoItem('生产批号', food.batchNumber ?? '-'),
                _buildInfoItem('生产日期', food.createdAt ?? '-'),
                _buildInfoItem('过期日期', food.expiresAt ?? '-'),
                _buildInfoItem('产品标准号', food.standardCode ?? '-'),
                _buildInfoItem('生产许可证', food.licenseNumber ?? '-'),
                _buildInfoItem('检验报告号', food.inspectionReportNo ?? '-'),
                _buildInfoItem('食品来源', food.source ?? '-'),
                _buildInfoItem(
                  '创建企业',
                  food.createEnterpriseName ?? '-',
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建时间轴步骤条
  Widget _buildTimelineSteps(FoodTraceTimeline timeline) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: timeline.nodes.length,
      itemBuilder: (context, index) {
        final node = timeline.nodes[index];
        return BrnStepLine(
          lineWidth: 1,
          lineColor: const [Color(0xFF3C9CFF), Color(0xFF2A82E4)],
          isDashLine: true,
          dashLength: 8,
          contentWidget: _buildTraceNodeCard(node, index),
        );
      },
    );
  }

  /// 构建追溯节点卡片
  Widget _buildTraceNodeCard(TraceNode node, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppConstants.spacingSmall),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE1EEFF), Color(0xFFFFFFFF)],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppConstants.radiusMedium),
                topRight: Radius.circular(AppConstants.radiusMedium),
              ),
            ),
            child: Text(
              node.enterpriseName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMedium,
            ),
            child: Column(
              children: [
                _buildNodeInfoItem('采购日期', node.purchaseDate),
                _buildNodeInfoItem('采购数量', '${node.purchaseQuantity}'),
                _buildNodeInfoItem('采购人', node.purchaser),
                if (node.voucherType != null && node.voucherType!.isNotEmpty)
                  _buildNodeInfoItem(
                    '采购凭证',
                    controller.getVoucherTypeText(node.voucherType),
                  ),
                if (node.inspector != null && node.inspector!.isNotEmpty)
                  _buildNodeInfoItem('验收人', node.inspector!),
                if (node.inspectionResult != null)
                  _buildNodeInfoItem(
                    '验收结果',
                    controller.getAcceptResultText(node.inspectionResult),
                  ),
                _buildNodeInfoItem('购货企业名称', node.enterpriseName),
                _buildNodeInfoItem('供货方', node.supplierName),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建节点信息项
  Widget _buildNodeInfoItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSmall),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F6FF), width: 1)),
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
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建信息项
  Widget _buildInfoItem(String label, String value, {bool isLast = false}) {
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
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
