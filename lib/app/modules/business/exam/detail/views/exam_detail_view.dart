import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/exam_detail_controller.dart';
import '../../widgets/question_review_card.dart';

class ExamDetailView extends GetView<ExamDetailController> {
  const ExamDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: const CommonAppBar(title: '考试详情'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final result = controller.resultDetail.value;
        if (result == null) {
          return const Center(
            child: Text(
              '暂无数据',
              style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: AppConstants.spacingMedium,
            right: AppConstants.spacingMedium,
            top: AppConstants.spacingMedium,
            bottom: AppConstants.spacingMedium + 20, // 额外底部间距避免遮挡
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 成绩卡片
              _buildScoreCard(result),
              const SizedBox(height: AppConstants.spacingMedium),

              // 考试信息
              _buildInfoCard(),
              const SizedBox(height: AppConstants.spacingMedium),

              // 错题列表
              if (controller.wrongQuestions.isNotEmpty)
                _buildWrongQuestionsSection(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildScoreCard(dynamic result) {
    final score = result.paperInfo.totalScore ?? 0;
    final passScore = result.examInfo.passScore ?? 0;
    final isPassed = controller.isPass;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B528D).withValues(alpha: 0.08),
            blurRadius: AppConstants.spacingMedium,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            isPassed ? '恭喜，考试通过' : '很遗憾，未能通过',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: AppConstants.spacingMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    score.toString(),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: isPassed
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFF43F5E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '考试成绩',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    passScore.toString(),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: isPassed
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFF43F5E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '及格线',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMedium),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMedium,
              vertical: AppConstants.spacingXSmall,
            ),
            decoration: BoxDecoration(
              color: isPassed
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
            ),
            child: Text(
              isPassed ? '已通过' : '未通过',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isPassed
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFEF4444),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingMedium),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3C9CFF),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.spacingMedium,
                  ),
                ),
              ),
              child: const Text(
                '返回考试记录',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWrongQuestionsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: AppConstants.spacingMedium,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: SectionTitle(title: '错题解析', marginBottom: 0),
          ),
          ...controller.wrongQuestions.asMap().entries.map((entry) {
            final item = entry.value;

            return Column(
              children: [
                const Divider(height: 1, color: Color(0xFFE5E7EB)),
                Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMedium),
                  child: QuestionReviewCard(
                    order: item.order,
                    typeLabel: item.typeLabel,
                    scoreLabel: item.scoreLabel,
                    question: item.question,
                    options: item.options,
                    userAnswer: item.userAnswer,
                    correctAnswer: item.correctAnswer,
                    analysis: item.analysis,
                    showDecoration: false,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    final infoList = controller.infoRows.toList();

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: AppConstants.spacingMedium,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: '考试信息', marginBottom: AppConstants.spacingSmall),
          ...infoList.asMap().entries.map((entry) {
            final index = entry.key;
            final row = entry.value;
            final isLast = index == infoList.length - 1;

            return Container(
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : const Border(
                        bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                      ),
              ),
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.spacingSmall,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    row.label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  Text(
                    row.value,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
