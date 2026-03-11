import 'dart:async';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../../../../data/models/exam_model.dart';
import '../../../../data/repositories/exam_repository.dart';

/// 学习进度管理 Mixin
/// 提供统一的进度跟踪、计算和同步逻辑
mixin LearningProgressMixin on GetxController {
  final ExamRepository repository = ExamRepository();
  final Logger logger = Logger();

  // 课程数据
  final courseId = 0.obs;
  final courseDetail = Rxn<LearningCourseDetail>();
  final currentChapterIndex = 0.obs;

  // 学习时长统计
  Timer? progressTimer;
  final sessionStartTime = Rxn<DateTime>();
  final currentBaseLearnedSeconds = 0.obs;
  final elapsedSeconds = 0.obs;
  int progressTick = 0;

  // 进度同步控制
  final lastSyncedCourseProgress = 0.obs;
  final lastSyncedChapterProgress = 0.obs;
  final syncingCourse = false.obs;
  final syncingChapter = false.obs;
  bool hasUpdatedOnExit = false;
  bool isSwitchingChapter = false; // 章节切换标志

  // 记录是否已创建学习记录（用于 POST/PUT 策略）
  bool _courseRecordCreated = false;
  bool _chapterRecordCreated = false;

  // 通用 getter
  LearningCourseItem? get course => courseDetail.value?.course;
  List<LearningChapter> get chapters => courseDetail.value?.chapters ?? [];
  bool get hasChapters => chapters.isNotEmpty;
  LearningChapter? get currentChapter =>
      hasChapters ? chapters[currentChapterIndex.value] : null;

  /// 当前已学习秒数
  int get currentLearnedSeconds {
    final elapsed = elapsedSeconds.value;
    return currentBaseLearnedSeconds.value + elapsed;
  }

  /// 当前章节进度
  int get currentChapterProgress {
    // 章节切换期间返回缓存值,避免触发 UI 重建
    if (isSwitchingChapter) return lastSyncedChapterProgress.value;

    if (!hasChapters || currentChapter == null) return 0;

    final total = toInt(currentChapter!.duration);
    if (total == 0) return 0;

    final learned = currentLearnedSeconds.clamp(0, total);
    return ((learned / total) * 100).clamp(0, 100).toInt();
  }

  /// 整体进度（基于时长加权计算）
  int get overallProgress {
    if (hasChapters) {
      final totalDuration = chapters.fold<int>(
        0,
        (sum, ch) => sum + toInt(ch.duration),
      );
      if (totalDuration == 0) return 0;

      int learnedSeconds = 0;
      for (var ch in chapters) {
        final total = toInt(ch.duration);
        final isCurrent = ch.chapterId == currentChapter?.chapterId;

        if (isCurrent) {
          // 当前章节：使用实时计算的学习秒数
          final learned = currentLearnedSeconds.clamp(0, total);
          learnedSeconds += learned;
          logger.d(
            '📖 当前章节 ${ch.chapterTitle}: 学习 $learned/$total 秒, 实时进度 $currentChapterProgress%, isCompleted: ${ch.isCompleted}, 服务器进度: ${ch.learningProgress}%',
          );
        } else {
          // 其他章节：优先检查是否已完成
          if (ch.isCompleted || (ch.learningProgress ?? 0) >= 100) {
            learnedSeconds += total;
            logger.d(
              '✅ 已完成章节 ${ch.chapterTitle}: 计入 $total/$total 秒, isCompleted: ${ch.isCompleted}, 服务器进度: ${ch.learningProgress}%',
            );
          } else {
            final recordedSeconds = toInt(ch.totalLearningDuration);
            learnedSeconds += recordedSeconds.clamp(0, total);
            logger.d(
              '📚 其他章节 ${ch.chapterTitle}: 计入 $recordedSeconds/$total 秒, 服务器进度: ${ch.learningProgress}%',
            );
          }
        }
      }

      final progress = ((learnedSeconds / totalDuration) * 100)
          .clamp(0, 100)
          .toInt();
      logger.d('🎯 课程总进度: $learnedSeconds/$totalDuration 秒 = $progress%');
      return progress;
    }

    final total = course?.courseTotalDuration ?? 0;
    if (total == 0) return 0;

    final learned = currentLearnedSeconds.clamp(0, total);
    return ((learned / total) * 100).clamp(0, 100).toInt();
  }

  /// 初始化基础秒数
  void initializeBaseSeconds() {
    if (hasChapters && currentChapter != null) {
      currentBaseLearnedSeconds.value = toInt(
        currentChapter!.totalLearningDuration,
      );

      // 检查章节是否已有学习记录
      _chapterRecordCreated =
          currentChapter!.learningStartTime != null ||
          (currentChapter!.totalLearningDuration != null &&
              toInt(currentChapter!.totalLearningDuration) > 0);
    } else {
      currentBaseLearnedSeconds.value = toInt(course?.totalLearningDuration);
    }

    // 检查课程是否已有学习记录
    _courseRecordCreated =
        course?.learningStartTime != null ||
        (course?.totalLearningDuration != null &&
            toInt(course!.totalLearningDuration) > 0);

    lastSyncedCourseProgress.value = course?.learningProgress.toInt() ?? 0;
    lastSyncedChapterProgress.value =
        currentChapter?.learningProgress?.toInt() ?? 0;
  }

  /// 重置章节记录状态（切换章节时调用）
  void resetChapterRecordState() {
    if (hasChapters && currentChapter != null) {
      _chapterRecordCreated =
          currentChapter!.learningStartTime != null ||
          (currentChapter!.totalLearningDuration != null &&
              toInt(currentChapter!.totalLearningDuration) > 0);
      logger.d('重置章节记录状态: $_chapterRecordCreated');
    } else {
      _chapterRecordCreated = false;
    }
  }

  /// 获取已过去的秒数
  int getElapsedSeconds() {
    if (sessionStartTime.value == null) return 0;
    final diff = DateTime.now().difference(sessionStartTime.value!).inSeconds;
    return diff > 0 ? diff : 0;
  }

  /// 启动进度计时器
  void startProgressTimer() {
    if (progressTimer != null) return;

    sessionStartTime.value = DateTime.now();

    progressTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      progressTick++;
      elapsedSeconds.value = getElapsedSeconds();

      // 每 5 秒同步一次进度
      if (progressTick % 5 == 0) {
        syncLearningProgress();
      }
    });
  }

  /// 停止进度计时器
  void stopProgressTimer() {
    progressTimer?.cancel();
    progressTimer = null;
  }

  /// 退出时更新
  Future<void> updateOnExit() async {
    if (hasUpdatedOnExit) return;
    hasUpdatedOnExit = true;

    try {
      await syncLearningProgress(force: true);
    } catch (e) {
      logger.e('离开时更新学习记录失败', error: e);
    }
  }

  /// 同步学习进度
  Future<void> syncLearningProgress({bool force = false}) async {
    if (syncingChapter.value || syncingCourse.value) return;

    try {
      if (hasChapters && currentChapter != null) {
        await syncChapterLearning(force);
      }

      // 如果当前章节进度已经 100%，且课程进度还没有 100%，则不更新课程进度
      // 等切换到新章节时再更新
      final chapterProgress = currentChapterProgress;
      final courseProgress = overallProgress;

      if (chapterProgress >= 100 && courseProgress < 100 && !force) {
        logger.d('当前章节已完成，等待切换到新章节时再更新课程进度');
        return;
      }

      await syncCourseLearning(force);
    } catch (e) {
      logger.e('同步学习进度失败', error: e);
    }
  }

  /// 同步章节学习进度
  Future<void> syncChapterLearning(bool force) async {
    if (!hasChapters || currentChapter == null) return;
    if (syncingChapter.value) return;

    final progress = currentChapterProgress;

    if (!force && !shouldSync(progress, lastSyncedChapterProgress.value)) {
      return;
    }

    syncingChapter.value = true;

    try {
      final payload = {
        'courseId': courseId.value,
        'chapterId': currentChapter!.chapterId,
        'learningProgress': progress,
        'totalLearningDuration': currentLearnedSeconds.toString(),
        'completionStatus': progress >= 100 ? 1 : 0,
      };

      logger.d('同步章节进度: $payload');

      // 使用状态标志判断是否使用 PUT
      await postOrPut('chapter', payload, _chapterRecordCreated);

      // 第一次成功后，标记为已创建
      _chapterRecordCreated = true;

      lastSyncedChapterProgress.value = progress;
      logger.d('章节进度同步成功: $progress%');
    } catch (e) {
      logger.e('章节进度同步失败', error: e);
    } finally {
      syncingChapter.value = false;
    }
  }

  /// 同步课程学习进度
  Future<void> syncCourseLearning(bool force) async {
    if (syncingCourse.value) return;

    final progress = overallProgress;

    if (!force && !shouldSync(progress, lastSyncedCourseProgress.value)) {
      return;
    }

    syncingCourse.value = true;

    try {
      final coursePayload = {
        'courseId': courseId.value,
        'learningProgress': progress,
        'totalLearningDuration': getCourseLearnedSeconds().toString(),
        'completionStatus': progress >= 100 ? 1 : 0,
        'lastChapterId': currentChapter?.chapterId,
      };

      logger.d('同步课程进度: $coursePayload');

      // 使用状态标志判断是否使用 PUT
      await postOrPut('course', coursePayload, _courseRecordCreated);

      // 第一次成功后，标记为已创建
      _courseRecordCreated = true;

      lastSyncedCourseProgress.value = progress;
      logger.d('课程进度同步成功: $progress%');
    } catch (e) {
      logger.e('课程进度同步失败', error: e);
    } finally {
      syncingCourse.value = false;
    }
  }

  /// 判断是否需要同步
  bool shouldSync(int progress, int lastSynced) {
    // 如果进度已经是 100% 且上次同步也是 100%，不需要再同步
    if (progress >= 100 && lastSynced >= 100) return false;

    // 如果进度达到 100%，需要同步一次
    if (progress >= 100) return true;

    // 进度变化超过 10% 时同步
    return progress - lastSynced >= 10;
  }

  /// POST 或 PUT 请求
  Future<void> postOrPut(
    String type,
    Map<String, dynamic> payload,
    bool usePut,
  ) async {
    // 根据是否已开始学习来决定使用 POST 还是 PUT
    if (usePut) {
      // 已经开始学习，使用 PUT 更新
      try {
        if (type == 'course') {
          await repository.updateCourseLearning(payload);
        } else {
          await repository.updateChapterLearning(payload);
        }
        return;
      } catch (error) {
        logger.e('PUT 更新失败', error: error);
        rethrow;
      }
    } else {
      // 首次学习，使用 POST 创建
      try {
        if (type == 'course') {
          await repository.createCourseLearning(payload);
        } else {
          await repository.createChapterLearning(payload);
        }
        return;
      } catch (error) {
        final errorMsg = error.toString();

        // 如果返回"已存在"错误，说明服务器已有记录，改用 PUT
        if (errorMsg.contains('已存在') ||
            errorMsg.contains('重复添加') ||
            errorMsg.contains('已开始学习')) {
          logger.d('记录已存在，改用 PUT 更新');
          if (type == 'course') {
            await repository.updateCourseLearning(payload);
          } else {
            await repository.updateChapterLearning(payload);
          }
        } else {
          // 其他错误直接抛出
          logger.e('POST 创建失败', error: error);
          rethrow;
        }
      }
    }
  }

  /// 获取课程总学习秒数
  int getCourseLearnedSeconds() {
    if (!hasChapters) {
      return currentLearnedSeconds;
    }

    int total = 0;
    for (var ch in chapters) {
      final dur = toInt(ch.duration);
      final isCurrent = ch.chapterId == currentChapter?.chapterId;

      if (ch.isCompleted || (ch.learningProgress ?? 0) >= 100) {
        total += dur;
      } else if (isCurrent) {
        final learned = currentLearnedSeconds.clamp(0, dur);
        total += learned;
      } else {
        final recordedSeconds = toInt(ch.totalLearningDuration);
        total += recordedSeconds.clamp(0, dur);
      }
    }

    return total;
  }

  /// 格式化时长
  String formatDuration(dynamic seconds) {
    final totalSeconds = toInt(seconds);
    if (totalSeconds <= 0) return '00:00:00';

    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final secs = totalSeconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  /// 转换为整数
  int toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  /// 判断章节是否解锁
  bool isChapterUnlocked(int index) {
    if (index == 0) return true;

    final previousChapter = chapters[index - 1];
    final previousIndex = index - 1;

    // 如果是当前章节的前一章，使用实时计算的进度
    if (previousIndex == currentChapterIndex.value) {
      return currentChapterProgress >= 100;
    }

    // 否则使用服务器返回的进度
    return previousChapter.isCompleted ||
        (previousChapter.learningProgress ?? 0) >= 100;
  }

  /// 选择初始章节
  void selectInitialChapter() {
    if (!hasChapters) return;

    final unfinishedIndex = chapters.indexWhere(
      (ch) => (ch.learningProgress ?? 0) < 100 && ch.completionStatus != 1,
    );

    if (unfinishedIndex >= 0) {
      currentChapterIndex.value = unfinishedIndex;
      return;
    }

    if (course?.lastChapterId != null) {
      final idx = chapters.indexWhere(
        (ch) => ch.chapterId == course!.lastChapterId,
      );
      if (idx >= 0) {
        currentChapterIndex.value = idx;
        return;
      }
    }

    currentChapterIndex.value = 0;
  }
}
