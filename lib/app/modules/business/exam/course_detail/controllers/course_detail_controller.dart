import 'package:get/get.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../../../../routes/app_pages.dart';

class CourseDetailController extends GetxController {
  final ExamRepository _repository = ExamRepository();

  final courseId = 0.obs;
  final isLoading = false.obs;
  final courseDetail = Rxn<LearningCourseDetail>();

  LearningCourseItem? get course => courseDetail.value?.course;
  List<LearningChapter> get chapters => courseDetail.value?.chapters ?? [];
  bool get hasChapters => chapters.isNotEmpty;

  /// 获取当前正在学习的章节（第一个未完成的章节）
  LearningChapter? get currentChapter {
    if (!hasChapters) return null;

    // 查找第一个未完成的章节
    final unfinishedIndex = chapters.indexWhere(
      (ch) => (ch.learningProgress ?? 0) < 100 && ch.completionStatus != 1,
    );

    if (unfinishedIndex >= 0) {
      return chapters[unfinishedIndex];
    }

    // 如果所有章节都完成了，返回最后一个章节
    return chapters.isNotEmpty ? chapters.last : null;
  }

  /// 获取当前章节的索引
  int get currentChapterIndex {
    if (!hasChapters || currentChapter == null) return 0;

    final index = chapters.indexWhere(
      (ch) => ch.chapterId == currentChapter!.chapterId,
    );

    return index >= 0 ? index : 0;
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['courseId'] != null) {
      courseId.value = args['courseId'] as int;
      fetchCourseDetail();
    }
  }

  @override
  void onReady() {
    super.onReady();
    // 监听页面返回事件，刷新数据
    ever(Get.currentRoute.obs, (_) {
      if (Get.currentRoute == Routes.COURSE_DETAIL) {
        fetchCourseDetail();
      }
    });
  }

  /// 获取课程详情
  Future<void> fetchCourseDetail() async {
    if (isLoading.value) return;

    isLoading.value = true;
    try {
      final detail = await _repository.getCourseDetail(courseId.value);
      courseDetail.value = detail;
    } catch (e) {
      Get.snackbar(
        '错误',
        e is ApiException ? e.message : '获取课程详情失败',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 开始学习
  void startLearning() async {
    if (course == null) return;

    // 根据课程类型跳转到不同的学习页面
    if (course!.courseType == '2') {
      // 视频类 - 传递当前章节索引
      final result = await Get.toNamed(
        Routes.VIDEO_LEARN,
        arguments: {
          'courseId': courseId.value,
          'courseDetail': courseDetail.value,
          'initialChapterIndex': currentChapterIndex, // 传递当前章节索引
        },
      );

      // 学习页面返回后，等待一下再刷新（确保服务器同步完成）
      if (result != null && result['updated'] == true) {
        // 延迟 500ms 后刷新，确保服务器数据已更新
        await Future.delayed(const Duration(milliseconds: 500));
        await fetchCourseDetail();
      }
    } else {
      // 图文类 - 传递当前章节索引
      final result = await Get.toNamed(
        Routes.DOCUMENT_LEARN,
        arguments: {
          'courseId': courseId.value,
          'courseDetail': courseDetail.value,
          'initialChapterIndex': currentChapterIndex, // 传递当前章节索引
        },
      );

      // 学习页面返回后，等待一下再刷新（确保服务器同步完成）
      if (result != null && result['updated'] == true) {
        // 延迟 500ms 后刷新，确保服务器数据已更新
        await Future.delayed(const Duration(milliseconds: 500));
        await fetchCourseDetail();
      }
    }
  }

  /// 格式化时长（秒 -> HH:MM:SS）
  String formatDuration(dynamic seconds) {
    final totalSeconds = int.tryParse(seconds?.toString() ?? '0') ?? 0;
    if (totalSeconds <= 0) return '00:00:00';

    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final secs = totalSeconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }
}
