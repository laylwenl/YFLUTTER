import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../widgets/section_title/section_title.dart';
import '../controllers/exam_profile_controller.dart';

/// 最近学习卡片组件
class RecentLearningCard extends StatelessWidget {
  final TrainingCourse? lastLearningCourse;

  const RecentLearningCard({super.key, required this.lastLearningCourse});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExamProfileController>();

    final course = lastLearningCourse;
    if (course == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(AppConstants.radiusMedium),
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
          SectionTitle(title: '最近学习'),
          Container(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FF),
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: AppConstants.spacingMedium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '学习进度',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                    ),
                    Text(
                      '${course.progress ?? 0}%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3C7DFF),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppConstants.spacingSmall),
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                  child: LinearProgressIndicator(
                    value: (course.progress ?? 0) / 100,
                    backgroundColor: const Color(0xFFE5E7EB),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF3C7DFF),
                    ),
                    minHeight: 8,
                  ),
                ),
                SizedBox(height: AppConstants.spacingMedium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '学习时长：${controller.formatDuration(course.duration)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    if (course.createTime != null)
                      Text(
                        course.createTime!.split(' ')[0],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
