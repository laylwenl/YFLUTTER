import 'package:bruno/bruno.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../widgets/index.dart';
import '../controllers/course_detail_controller.dart';

class CourseDetailView extends StatelessWidget {
  const CourseDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CourseDetailController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CommonAppBar(title: '课程详情'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3C9CFF)),
            ),
          );
        }

        if (controller.course == null) {
          return const Center(
            child: Text(
              '暂无课程信息',
              style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
            ),
          );
        }

        final course = controller.course!;
        final chapters = controller.chapters;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 课程封面和基本信息
                    _buildCourseHeader(course),
                    const SizedBox(height: 16),
                    // 课程统计信息
                    _buildCourseStats(course, chapters, controller),
                    const SizedBox(height: 16),
                    // 课程简介
                    if (course.courseDescription != null &&
                        course.courseDescription!.isNotEmpty)
                      _buildCourseDescription(course),
                    const SizedBox(height: 16),
                    // 章节列表
                    if (chapters.isNotEmpty)
                      _buildChapterList(chapters, controller),
                  ],
                ),
              ),
            ),
            // 吸底按钮
            _buildBottomButton(controller),
          ],
        );
      }),
    );
  }

  Widget _buildCourseHeader(LearningCourseItem course) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 课程封面
          if (course.courseImageUrl != null &&
              course.courseImageUrl!.isNotEmpty)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: CachedNetworkImage(
                imageUrl: course.courseImageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: const Color(0xFFF1F5F9),
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF667EEA),
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: const Color(0xFFF1F5F9),
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
              ),
            ),
          // 课程标题和分类
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        course.courseName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        course.courseCategoryName ?? '课程',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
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

  Widget _buildCourseStats(
    LearningCourseItem course,
    List<LearningChapter> chapters,
    CourseDetailController controller,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMedium),
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 学习进度
          _buildProgressSection(course),
          const SizedBox(height: 20),
          // 统计信息
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.timer_outlined,
                  value: controller.formatDuration(course.courseTotalDuration),
                  label: '总时长',
                  color: const Color(0xFF667EEA),
                ),
              ),
              Container(width: 1, height: 40, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.access_time_outlined,
                  value: controller.formatDuration(
                    course.totalLearningDuration,
                  ),
                  label: '已学时长',
                  color: const Color(0xFF10B981),
                ),
              ),
              Container(width: 1, height: 40, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.menu_book_outlined,
                  value: '${chapters.length}',
                  label: '章节',
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(LearningCourseItem course) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '学习进度',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF475569),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${course.learningProgress.toInt()}%',
              style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF667EEA),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          child: LinearProgressIndicator(
            value: course.learningProgress / 100,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
            minHeight: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildCourseDescription(LearningCourseItem course) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMedium),
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: '课程简介',
            fontSize: 16,
            textColor: Color(0xFF1E293B),
            underlineWidth: 32,
            underlineHeight: 3,
            marginBottom: 12,
            gradientStartColor: Color(0xFF667EEA),
            gradientEndColor: Color(0xFFBBCBFE),
          ),
          Text(
            course.courseDescription!,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF475569),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterList(
    List<LearningChapter> chapters,
    CourseDetailController controller,
  ) {
    return Container(
      margin: const EdgeInsets.only(
        left: AppConstants.spacingMedium,
        right: AppConstants.spacingMedium,
        bottom: AppConstants.spacingMedium,
      ),
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: '课程章节',
            fontSize: 16,
            textColor: const Color(0xFF1E293B),
            underlineWidth: 32,
            underlineHeight: 3,
            marginBottom: 16,
            gradientStartColor: const Color(0xFF667EEA),
            gradientEndColor: const Color(0xFFBBCBFE),
            trailing: Text(
              '共 ${chapters.length} 章',
              style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
            ),
          ),
          ...List.generate(chapters.length, (index) {
            final chapter = chapters[index];
            final isCompleted =
                chapter.isCompleted || (chapter.learningProgress ?? 0) >= 100;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                border: Border.all(
                  color: isCompleted
                      ? const Color(0xFF10B981).withValues(alpha: 0.3)
                      : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  // 章节序号
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF10B981)
                          : const Color(0xFF667EEA).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusMedium,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(
                              Icons.check,
                              size: 18,
                              color: Colors.white,
                            )
                          : Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF667EEA),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // 章节信息
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapter.chapterTitle,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              size: 14,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              controller.formatDuration(chapter.duration),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            if (chapter.learningProgress != null &&
                                chapter.learningProgress! > 0) ...[
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? const Color(
                                          0xFF10B981,
                                        ).withValues(alpha: 0.1)
                                      : const Color(
                                          0xFF667EEA,
                                        ).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusMedium,
                                  ),
                                ),
                                child: Text(
                                  '${chapter.learningProgress!.toInt()}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isCompleted
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFF667EEA),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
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

  Widget _buildBottomButton(CourseDetailController controller) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: BrnBigMainButton(title: '开始学习', onTap: controller.startLearning),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }
}
