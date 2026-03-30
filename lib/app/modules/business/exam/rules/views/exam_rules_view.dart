import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/exam_rules_controller.dart';
import '../widgets/exam_info_row.dart';

class ExamRulesView extends GetView<ExamRulesController> {
  const ExamRulesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: const CommonAppBar(title: '考试须知'),
      body: Obx(() {
        final exam = controller.examData.value;
        if (exam == null) {
          return const Center(
            child: Text(
              '加载中...',
              style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
            ),
          );
        }

        final examInfo = exam.examInfo;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 考试名称 - 使用自定义样式
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppConstants.spacingMedium),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        examInfo.examName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingMedium),

                    // 考试信息卡片
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingMedium),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle(
                            title: '考试信息',
                            marginBottom: AppConstants.spacingMedium,
                          ),
                          ExamInfoRow(
                            label: '考生姓名：',
                            value: controller.username.value,
                          ),
                          ExamInfoRow(
                            label: '考试时长：',
                            value: '${examInfo.examDuration ?? 0}分钟',
                          ),
                          ExamInfoRow(
                            label: '试卷总分：',
                            value: '${examInfo.totalScore ?? 0}分',
                          ),
                          ExamInfoRow(
                            label: '及格分数：',
                            value: '${examInfo.passScore ?? 0}分',
                          ),
                          const ExamInfoRow(label: '考试类型：', value: '常规考试'),
                          const ExamInfoRow(label: '考试范围：', value: '完全公开'),
                          ExamInfoRow(
                            label: '难度等级：',
                            value: examInfo.difficultyLevelName ?? '简单',
                          ),
                          ExamInfoRow(
                            label: '人员层级：',
                            value: examInfo.employeeLevelName ?? '主要负责人',
                            showDivider: false,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppConstants.spacingMedium),

                    // 考试规则卡片
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingMedium),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMedium,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle(
                            title: '考试规则',
                            marginBottom: AppConstants.spacingMedium,
                          ),
                          _buildRuleItem('1. 考试开始后立即计时，请合理安排答题时间'),
                          _buildRuleItem('2. 考试过程中请勿切换应用或退出，否则将清空本次机会'),
                          _buildRuleItem('3. 所有题目答完后请仔细检查，提交后不可修改'),
                          _buildRuleItem(
                            '4. 考试结束后系统将自动提交试卷',
                            showDivider: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 吸底按钮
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
                  child: SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: controller.startExam,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3C9CFF),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSmall,
                          ),
                        ),
                      ),
                      child: const Text(
                        '开始考试',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildRuleItem(String text, {bool showDivider = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSmall),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4B5563),
              height: 1.6,
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1, color: Color(0xFFF3F4F6)),
      ],
    );
  }
}
