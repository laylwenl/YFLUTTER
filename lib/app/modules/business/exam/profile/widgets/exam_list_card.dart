import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam/exam_list_model.dart';

/// 考试列表卡片组件
class ExamListCard extends StatelessWidget {

  const ExamListCard({
    required this.examList, required this.onMoreTap, required this.onExamTap, super.key,
  });
  final List<ExamListItem> examList;
  final VoidCallback onMoreTap;
  final Function(ExamListItem) onExamTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.radiusMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '考试情况',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
              GestureDetector(
                onTap: onMoreTap,
                child: const Text(
                  '更多',
                  style: TextStyle(fontSize: 14, color: Color(0xFF3C9CFF)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMedium),
          // 考试列表
          if (examList.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  '暂无考试',
                  style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
                ),
              ),
            )
          else
            ...examList.asMap().entries.map((entry) {
              final index = entry.key;
              final exam = entry.value;
              return _buildExamItem(exam, isLast: index == examList.length - 1);
            }),
        ],
      ),
    );
  }

  Widget _buildExamItem(ExamListItem exam, {bool isLast = false}) {
    // 判断是否阅卷中
    final isGrading = exam.status == ExamStatus.grading;

    // 判断是否可以使用按钮（只有 canTakeExam 为 true 且不是阅卷中才能点击）
    final isEnable = exam.canTakeExam && !isGrading;

    // 按钮文本
    final buttonText = exam.buttonText;

    // 是否已过期
    final isExpired = exam.isExpired;

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : AppConstants.spacingMedium),
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FF),
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.examInfo.examName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.spacingXSmall),
                // 发布时间
                if (exam.examInfo.publishTime != null)
                  Text(
                    '发布时间：${exam.examInfo.publishTime}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                // 过期时间
                if (exam.examInfo.deadlineTime != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '过期时间：${exam.examInfo.deadlineTime}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isExpired
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF9CA3AF),
                        fontWeight: isExpired
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingMedium),
          BrnSmallMainButton(
            title: buttonText,
            onTap: isEnable ? () => onExamTap(exam) : null,
            isEnable: isEnable,
          ),
        ],
      ),
    );
  }
}
