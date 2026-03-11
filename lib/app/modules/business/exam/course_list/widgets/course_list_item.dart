import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam_model.dart';

/// 课程列表项 - 完全按照 uni 项目 CourseCard 设计
class CourseListItem extends StatelessWidget {
  final TrainingCourse course;
  final VoidCallback onTap;

  const CourseListItem({super.key, required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 课程封面图
          _buildCoverImage(),

          // 课程信息
          Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 课程标题
                Text(
                  course.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                    height: 1.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: AppConstants.spacingLarge),

                // 底部标签和按钮
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 标签组
                    Expanded(
                      child: Row(
                        children: [
                          // 学时标签（灰色背景，plain 样式）
                          if (course.creditHours != null &&
                              course.creditHours! > 0)
                            Container(
                              height: 24,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                  width: 0.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${course.creditHours}学时',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF1F2937),
                                  height: 1,
                                ),
                              ),
                            ),

                          if (course.creditHours != null &&
                              course.creditHours! > 0)
                            SizedBox(width: AppConstants.spacingSmall),

                          // 时长标签（蓝色背景，带时钟图标）
                          Container(
                            height: 24,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3C9CFF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatDuration(course.duration),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(width: AppConstants.spacingSmall),

                    // 去学习按钮
                    GestureDetector(
                      onTap: onTap,
                      child: Container(
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3C9CFF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              '去学习',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                                height: 1,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward,
                              size: 14,
                              color: Colors.white,
                            ),
                          ],
                        ),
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

  /// 构建封面图
  Widget _buildCoverImage() {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppConstants.radiusMedium),
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 背景图片
            if (course.coverImage != null && course.coverImage!.isNotEmpty)
              Image.network(
                course.coverImage!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholder();
                },
              )
            else
              _buildPlaceholder(),

            // 学习状态标签（左上角）
            if (course.progress != null)
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(course.progress!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getStatusText(course.progress!),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

            // 课程类型标签（右上角）
            if (course.courseTypeName != null)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3C9CFF).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    course.courseTypeName!,
                    style: const TextStyle(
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

  /// 构建占位图
  Widget _buildPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE0E0E0), Color(0xFFF5F5F5)],
        ),
      ),
      child: const Center(
        child: Text(
          '课程封面',
          style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
        ),
      ),
    );
  }

  /// 获取学习状态文本
  String _getStatusText(int progress) {
    if (progress == 0) {
      return '未学习';
    } else if (progress >= 100) {
      return '已完成';
    } else {
      return '学习中 $progress%';
    }
  }

  /// 获取学习状态颜色
  Color _getStatusColor(int progress) {
    if (progress == 0) {
      return const Color(0xFF9CA3AF).withValues(alpha: 0.9);
    } else if (progress >= 100) {
      return const Color(0xFF22C55E).withValues(alpha: 0.9);
    } else {
      return const Color(0xFF3B82F6).withValues(alpha: 0.9);
    }
  }

  /// 格式化时长（秒转为可读格式）
  String _formatDuration(int? duration) {
    if (duration == null || duration == 0) return '0分钟';

    if (duration < 60) {
      return '${duration}秒';
    } else if (duration < 3600) {
      final minutes = duration ~/ 60;
      final seconds = duration % 60;
      return seconds > 0 ? '${minutes}分钟${seconds}秒' : '${minutes}分钟';
    } else {
      final hours = duration ~/ 3600;
      final minutes = (duration % 3600) ~/ 60;
      return minutes > 0 ? '${hours}小时${minutes}分钟' : '${hours}小时';
    }
  }
}
