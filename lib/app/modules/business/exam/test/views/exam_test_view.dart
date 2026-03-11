import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../../../../../data/models/exam/exam_list_model.dart';
import '../../../../../data/models/exam/exam_record_model.dart';
import '../controllers/exam_test_controller.dart';

class ExamTestView extends GetView<ExamTestController> {
  const ExamTestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(title: '考试中心', showLeading: false),
      body: SafeArea(
        child: Column(
          children: [
            // Tab栏
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  const Divider(height: 1, color: Color(0xFFE5E7EB)),
                  TabBar(
                    controller: controller.tabController,
                    labelColor: const Color(0xFF3C9CFF),
                    unselectedLabelColor: const Color(0xFF666666),
                    indicatorColor: const Color(0xFF3C9CFF),
                    indicatorWeight: 2,
                    labelStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                    tabs: const [
                      Tab(text: '考试列表'),
                      Tab(text: '考试记录'),
                    ],
                  ),
                ],
              ),
            ),
            // Tab内容
            Expanded(
              child: TabBarView(
                controller: controller.tabController,
                children: [_buildExamListTab(), _buildRecordListTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 考试列表Tab
  Widget _buildExamListTab() {
    return Obx(() {
      return CommonListView(
        itemCount: controller.examList.length,
        isLoading: controller.isLoadingExam.value,
        isLoadingMore: controller.isLoadingMoreExam.value,
        hasMore: controller.hasMoreExam.value,
        isEmpty: controller.examList.isEmpty,
        emptyWidget: CommonEmptyState.noData(title: '暂无考试'),
        onRefresh: () => controller.fetchExamList(isRefresh: true),
        onLoadMore: controller.loadMoreExam,
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        itemBuilder: (context, index) {
          final exam = controller.examList[index];
          return _buildExamCard(exam);
        },
      );
    });
  }

  /// 考试记录Tab
  Widget _buildRecordListTab() {
    return Column(
      children: [
        // 搜索栏
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingMedium),
          child: CommonSearchBar(
            hintText: '请输入考试名称',
            backgroundColor: Colors.white,
            actionBackgroundColor: const Color(0xFF3C9CFF),
            actionTextColor: Colors.white,
            iconColor: const Color(0xFF999999),
            textColor: const Color(0xFF333333),
            hintTextColor: const Color(0xFF999999),
            onSearch: controller.searchRecord,
            borderRadius: AppConstants.spacingMedium,
          ),
        ),
        // 列表
        Expanded(
          child: Obx(() {
            return CommonListView(
              itemCount: controller.recordList.length,
              isLoading: controller.isLoadingRecord.value,
              isLoadingMore: controller.isLoadingMoreRecord.value,
              hasMore: controller.hasMoreRecord.value,
              isEmpty: controller.recordList.isEmpty,
              emptyWidget: CommonEmptyState.noData(title: '暂无考试记录'),
              onRefresh: () => controller.fetchRecordList(isRefresh: true),
              onLoadMore: controller.loadMoreRecord,
              padding: const EdgeInsets.only(
                left: AppConstants.spacingMedium,
                right: AppConstants.spacingMedium,
                bottom: AppConstants.spacingMedium,
              ),
              itemBuilder: (context, index) {
                final record = controller.recordList[index];
                return _buildRecordCard(record);
              },
            );
          }),
        ),
      ],
    );
  }

  /// 考试卡片
  Widget _buildExamCard(ExamListItem exam) {
    final examInfo = exam.examInfo;
    final canClick = controller.canClickExam(exam);
    final statusText = controller.getExamStatusText(exam);
    final statusType = controller.getExamStatusType(exam);

    return GestureDetector(
      onTap: canClick ? () => controller.handleExamClick(exam) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    examInfo.examName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.getExamDesc(exam),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppConstants.spacingMedium),
            _buildStatusButton(statusText, statusType, canClick),
          ],
        ),
      ),
    );
  }

  /// 状态按钮
  Widget _buildStatusButton(String text, String type, bool enabled) {
    Color backgroundColor;
    Color textColor;

    switch (type) {
      case 'warning':
        backgroundColor = const Color(0xFFFFF7E6);
        textColor = const Color(0xFFF59E0B);
        break;
      case 'success':
        backgroundColor = const Color(0xFFE6F7F1);
        textColor = const Color(0xFF22C55E);
        break;
      default:
        backgroundColor = const Color(0xFF3C9CFF);
        textColor = Colors.white;
    }

    if (!enabled) {
      backgroundColor = const Color(0xFFF3F4F6);
      textColor = const Color(0xFF9CA3AF);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// 考试记录卡片
  Widget _buildRecordCard(ExamRecord record) {
    return CommonCard(
      title: record.examName,
      iconColor: const Color(0xFF3C9CFF),
      iconSize: 18,
      headerRight: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: record.score == null
              ? const Color(0xFFFEF3C7) // 阅卷中：黄色背景
              : (record.isPassed
                    ? const Color(0xFFE6F7F1)
                    : const Color(0xFFFEE2E2)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          record.passText,
          style: TextStyle(
            fontSize: 11,
            color: record.score == null
                ? const Color(0xFFD97706) // 阅卷中：橙色文字
                : (record.isPassed
                      ? const Color(0xFF22C55E)
                      : const Color(0xFFF43F5E)),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      content: Column(
        children: [
          _buildRecordInfoRow('考试次数', record.attemptLabel),
          _buildRecordInfoRow('开始时间', record.startTime),
          _buildRecordInfoRow('结束时间', record.endTime),
          _buildRecordInfoRow('耗时', '${record.duration}分钟'),
        ],
      ),
      footer: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  '得分',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  record.score?.toString() ?? '--',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF16A34A),
                  ),
                ),
                if (record.passScore > 0) ...[
                  Text(
                    '/${record.passScore.toInt()}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ],
            ),
            GestureDetector(
              onTap: record.score == null
                  ? null
                  : () => controller.viewRecordDetail(record),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: record.score == null
                      ? const Color(0xFFD1D5DB)
                      : const Color(0xFF3C9CFF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '查看详情',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 记录信息行
  Widget _buildRecordInfoRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: AppConstants.spacingXSmall,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 65,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
