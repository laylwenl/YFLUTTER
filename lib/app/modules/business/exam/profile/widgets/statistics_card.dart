import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam/exam_statistics_model.dart';
import '../../../../../widgets/section_title/section_title.dart';

/// 学习统计卡片组件
class StatisticsCard extends StatelessWidget {

  const StatisticsCard({required this.statistics, super.key});
  final ExamStatistics? statistics;

  @override
  Widget build(BuildContext context) {
    final stats = statistics;
    if (stats == null) {
      return const SizedBox.shrink();
    }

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
          const SectionTitle(title: '学习统计'),
          _buildStatsSection(
            icon: '📚',
            title: '课程学习',
            stats: [
              _buildStatBox('总课程数', '${stats.totalCourses}', null),
              _buildStatBox(
                '学习中',
                '${stats.learningCourses}',
                const Color(0xFF3C7DFF),
              ),
              _buildStatBox(
                '已完成',
                '${stats.completedCourses}',
                const Color(0xFF22C55E),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMedium),
          _buildStatsSection(
            icon: '📝',
            title: '考试情况',
            stats: [
              _buildStatBox(
                '待参加',
                '${stats.pendingExams}',
                const Color(0xFFF59E0B),
              ),
              _buildStatBox(
                '已参加',
                '${stats.completedExams}',
                const Color(0xFF22C55E),
              ),
            ],
          ),
          if (stats.pendingExams + stats.completedExams > 0) ...[
            const SizedBox(height: AppConstants.spacingMedium),
            _buildProgressBar(
              '考试完成进度',
              stats.examProgress,
              const Color(0xFF22C55E),
            ),
          ],
          if (stats.totalCourses > 0) ...[
            const SizedBox(height: AppConstants.spacingMedium),
            _buildProgressBar(
              '课程完成进度',
              stats.learningProgress,
              const Color(0xFF3C7DFF),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsSection({
    required String icon,
    required String title,
    required List<Widget> stats,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FF),
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: AppConstants.spacingXSmall),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4B5563),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMedium),
          Row(
            children: stats
                .map((stat) => Expanded(child: stat))
                .toList()
                .fold<List<Widget>>(
                  [],
                  (list, widget) => list.isEmpty
                      ? [widget]
                      : [
                          ...list,
                          const SizedBox(width: AppConstants.spacingMedium),
                          widget,
                        ],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color? color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        border: Border.all(
          color: color?.withValues(alpha: 0.3) ?? const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color ?? const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: AppConstants.spacingXSmall),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(String label, int progress, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4B5563),
              ),
            ),
            Text(
              '$progress%',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingSmall),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          child: LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
