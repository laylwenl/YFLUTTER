import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/exam_paper_controller.dart';
import '../widgets/question_card.dart';
import '../widgets/question_stats_table.dart';

class ExamPaperView extends GetView<ExamPaperController> {
  const ExamPaperView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (!didPop) {
          final shouldPop = await controller.handleBack();
          if (shouldPop) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7FB),
        appBar: CommonAppBar(
          titleWidget: Obx(() => Text(controller.examTitle.value)),
          title: '',
          onLeadingPressed: () async {
            final shouldPop = await controller.handleBack();
            if (shouldPop) {
              Get.back();
            }
          },
          actions: [
            Obx(() {
              final isWarning = controller.remainingSeconds <= 600;
              final shouldBlink = isWarning && controller.isTimeWarning.value;

              return Container(
                margin: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    controller.countdownText.value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: shouldBlink
                          ? const Color(0xFFEF4444) // 闪烁时红色
                          : (isWarning
                                ? const Color(0xFFF59E0B) // 警告时橙色
                                : const Color(0xFF2563EB)), // 正常时蓝色
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
        body: Obx(() {
          if (controller.loadingPaper.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.questions.isEmpty) {
            return const Center(
              child: Text(
                '暂无题目',
                style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
              ),
            );
          }

          return Column(
            children: [
              // 题目统计表格
              Padding(
                padding: const EdgeInsets.all(AppConstants.spacingMedium),
                child: QuestionStatsTable(
                  singleCount: controller.typeStats['single'] ?? 0,
                  multiCount: controller.typeStats['multi'] ?? 0,
                  judgeCount: controller.typeStats['judge'] ?? 0,
                  essayCount: controller.typeStats['essay'] ?? 0,
                  totalCount: controller.totalQuestions.value,
                ),
              ),

              // 题目卡片区域
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingMedium,
                  ),
                  child: Obx(() {
                    final question = controller.currentQuestion.value;
                    if (question == null) {
                      return const SizedBox.shrink();
                    }

                    return QuestionCard(
                      question: question,
                      currentIndex: controller.currentIndex.value,
                      totalQuestions: controller.totalQuestions.value,
                      currentAnswer: controller.getCurrentAnswer(
                        question.questionId,
                      ),
                      onSelect: controller.handleSelect,
                      onEssayInput: controller.handleEssayInput,
                      onPrev: controller.currentIndex.value > 0
                          ? controller.goPrev
                          : null,
                      onNext:
                          controller.currentIndex.value <
                              controller.totalQuestions.value - 1
                          ? controller.goNext
                          : null,
                    );
                  }),
                ),
              ),

              // 底部操作栏
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spacingMedium),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 答题状态
                        Obx(
                          () => Row(
                            children: [
                              _buildStatusItem(
                                '已答',
                                controller.answeredCount.value,
                                const Color(0xFF2563EB),
                              ),
                              const SizedBox(width: AppConstants.spacingMedium),
                              _buildStatusItem(
                                '未答',
                                controller.unansweredCount,
                                const Color(0xFFEF4444),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingSmall),
                        // 交卷按钮
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: controller.handleSubmit,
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
                              '交卷',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildStatusItem(String label, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$label：$count',
          style: const TextStyle(fontSize: 14, color: Color(0xFF4B5563)),
        ),
      ],
    );
  }
}
