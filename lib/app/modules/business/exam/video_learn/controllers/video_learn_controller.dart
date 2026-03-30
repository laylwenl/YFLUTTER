import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:video_player/video_player.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/network/api_exception.dart';
import '../../common/learning_progress_mixin.dart';

class VideoLearnController extends GetxController with LearningProgressMixin {
  final Logger _logger = Logger();

  // 视频播放器
  VideoPlayerController? videoController;
  final isVideoInitialized = false.obs;
  final isPlaying = false.obs;
  final videoError = ''.obs;
  final isLandscape = false.obs;
  final videoPosition = Duration.zero.obs;
  final videoDuration = Duration.zero.obs;
  final isLoading = false.obs;

  double? _lastTimeUpdate;
  bool _hasFetchedDetail = false;

  String? get currentUrl =>
      hasChapters ? currentChapter?.url : course?.courseUrl;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      courseId.value = args['courseId'] as int;
      final detail = args['courseDetail'];
      final initialIndex = args['initialChapterIndex'] as int?;

      if (detail != null) {
        courseDetail.value = detail;
        _hasFetchedDetail = true;

        if (initialIndex != null &&
            initialIndex >= 0 &&
            initialIndex < chapters.length) {
          currentChapterIndex.value = initialIndex;
        } else {
          selectInitialChapter();
        }

        initializeBaseSeconds();
      } else {
        // 延迟获取课程详情，不阻塞页面渲染
        Future.microtask(() => _fetchCourseDetail());
      }
    }
  }

  @override
  void onReady() {
    super.onReady();
    // 页面渲染完成后再初始化视频，避免卡顿
    if (_hasFetchedDetail) {
      _initializeVideo();
    }
  }

  @override
  void onClose() {
    stopProgressTimer();
    updateOnExit();

    // 先移除监听器，再释放控制器
    if (videoController != null) {
      videoController!.removeListener(_onVideoStateChanged);
      videoController!.pause();
      videoController!.dispose();
      videoController = null;
    }

    // 恢复屏幕方向
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.onClose();
  }

  /// 切换横竖屏
  void toggleOrientation() {
    isLandscape.value = !isLandscape.value;
    if (isLandscape.value) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  Future<void> _fetchCourseDetail() async {
    if (isLoading.value || _hasFetchedDetail) return;

    isLoading.value = true;
    try {
      final detail = await repository.getCourseDetail(courseId.value);
      courseDetail.value = detail;
      _hasFetchedDetail = true;
      selectInitialChapter();
      initializeBaseSeconds();
      await _initializeVideo();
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

  /// 初始化视频播放器
  Future<void> _initializeVideo() async {
    if (currentUrl == null || currentUrl!.isEmpty) {
      videoError.value = '视频地址为空';
      return;
    }

    try {
      _logger.d('开始初始化视频: $currentUrl');

      // 重置状态
      isVideoInitialized.value = false;
      isPlaying.value = false;
      videoError.value = '';

      // 释放旧的控制器
      if (videoController != null) {
        videoController!.removeListener(_onVideoStateChanged);
        await videoController!.dispose();
        videoController = null;
      }

      // 创建新的视频控制器
      videoController = VideoPlayerController.networkUrl(
        Uri.parse(currentUrl!),
      );

      // 初始化视频
      await videoController!.initialize();

      _logger.d('视频初始化成功，时长: ${videoController!.value.duration}');

      // 更新状态
      isVideoInitialized.value = true;
      videoDuration.value = videoController!.value.duration;
      videoPosition.value = Duration.zero;

      // 监听播放状态
      videoController!.addListener(_onVideoStateChanged);

      // 根据学习进度定位播放起始位置
      _seekToProgressPosition();

      // 自动开始播放
      await videoController!.play();
      isPlaying.value = true;

      // 启动进度计时器
      startProgressTimer();
    } on PlatformException catch (e) {
      // 处理平台特定的视频错误
      _logger.e('视频解码器错误', error: e);

      if (e.code == 'VideoError' ||
          e.message?.contains('Decoder init failed') == true) {
        videoError.value =
            '⚠️ 视频格式不兼容\n\n当前设备不支持 HEVC (H.265) 视频格式\n\n📌 解决方案：\n• 请联系管理员将视频转换为 H.264 格式\n• 或使用其他设备观看';

        Get.snackbar(
          '视频格式不兼容',
          '当前设备不支持 HEVC (H.265) 视频格式\n\n请联系管理员使用 ffmpeg 将视频转换为 H.264：\nffmpeg -i input.mp4 -c:v libx264 -crf 23 -c:a copy output.mp4',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFFEF3C7),
          colorText: const Color(0xFF92400E),
          duration: const Duration(seconds: 10),
          margin: const EdgeInsets.all(16),
        );
      } else {
        videoError.value = '视频加载失败: ${e.message ?? e.code}';

        Get.snackbar(
          '视频播放错误',
          e.message ?? '未知错误',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFFEE2E2),
          colorText: const Color(0xFF991B1B),
          duration: const Duration(seconds: 5),
        );
      }

      isVideoInitialized.value = false;
    } catch (e) {
      videoError.value = '视频加载失败: ${e.toString()}';
      isVideoInitialized.value = false;
      _logger.e('视频初始化失败', error: e);

      Get.snackbar(
        '视频播放错误',
        '视频加载失败，请检查网络连接或稍后重试',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFFEE2E2),
        colorText: const Color(0xFF991B1B),
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// 根据学习进度定位播放起始位置
  void _seekToProgressPosition() {
    if (videoController == null || !videoController!.value.isInitialized) {
      return;
    }

    final totalDuration = videoController!.value.duration;
    if (totalDuration.inSeconds == 0) return;

    // 获取当前章节的学习进度百分比
    final progressPercent = currentChapter?.learningProgress ?? 0.0;

    // 如果进度已经是100%，从头开始播放
    if (progressPercent >= 100) {
      _logger.d('章节已完成，从头开始播放');
      return;
    }

    // 如果进度为0或很小，从头开始
    if (progressPercent < 1) {
      _logger.d('章节未开始学习，从头开始播放');
      return;
    }

    // 根据进度百分比计算起始播放位置
    final startSeconds = (totalDuration.inSeconds * progressPercent / 100)
        .floor();
    final startPosition = Duration(seconds: startSeconds);

    _logger.d('根据学习进度 $progressPercent% 定位到 ${_formatDuration(startPosition)}');

    // 定位到计算出的位置
    videoController!.seekTo(startPosition);
    videoPosition.value = startPosition;
  }

  /// 格式化时长显示
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// 视频状态变化监听
  void _onVideoStateChanged() {
    if (videoController == null) return;

    final isCurrentlyPlaying = videoController!.value.isPlaying;
    final position = videoController!.value.position;
    final duration = videoController!.value.duration;

    // 更新 observable 变量
    videoPosition.value = position;
    videoDuration.value = duration;

    // 处理播放/暂停状态
    if (isCurrentlyPlaying != isPlaying.value) {
      isPlaying.value = isCurrentlyPlaying;

      if (isCurrentlyPlaying) {
        _handlePlay();
      } else {
        _handlePause();
      }
    }

    // 处理时间更新（用于同步进度）
    if (isCurrentlyPlaying) {
      _handleTimeUpdate(position.inSeconds.toDouble());
    }
  }

  void _handlePlay() {
    sessionStartTime.value ??= DateTime.now();
  }

  void _handlePause() {
    // 暂停时不需要特殊处理，计时器会继续运行
  }

  /// 处理时间更新（参照 uni 项目逻辑）
  void _handleTimeUpdate(double currentTime) {
    if (!isPlaying.value) return;

    sessionStartTime.value ??= DateTime.now();

    // 用播放器当前时间对齐，避免长时间暂停导致进度不涨
    final previous = _lastTimeUpdate ?? currentTime;
    final delta = currentTime - previous;
    _lastTimeUpdate = currentTime;

    if (delta > 0 && delta < 5) {
      // 防止快进导致的大跳跃
      currentBaseLearnedSeconds.value += delta.toInt();
      sessionStartTime.value = DateTime.now();
    }
  }

  /// 切换章节
  Future<void> selectChapter(int index) async {
    if (index == currentChapterIndex.value) return;

    if (!isChapterUnlocked(index)) {
      Get.snackbar(
        '提示',
        '请先完成前面的章节',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFFFEF3C7),
        colorText: const Color(0xFF92400E),
      );
      return;
    }

    _logger.d('开始切换章节: $index');

    // 设置切换标志
    isSwitchingChapter = true;
    isLoading.value = true;

    try {
      // 1. 先同步当前章节进度
      await syncLearningProgress(force: true);

      // 2. 停止计时器
      stopProgressTimer();

      // 3. 切换章节索引
      currentChapterIndex.value = index;
      _logger.d('章节索引已切换: ${currentChapterIndex.value}');

      // 4. 重置所有状态
      progressTick = 0;
      elapsedSeconds.value = 0;
      sessionStartTime.value = null;
      _lastTimeUpdate = null;

      // 5. 初始化新章节的基础秒数
      initializeBaseSeconds();
      _logger.d('新章节基础秒数: ${currentBaseLearnedSeconds.value}');

      // 6. 重置章节记录状态
      resetChapterRecordState();

      // 7. 重新初始化视频
      _logger.d('开始加载新章节视频: $currentUrl');
      await _initializeVideo();

      // 8. 刷新课程详情，获取最新的章节数据
      try {
        final detail = await repository.getCourseDetail(courseId.value);
        courseDetail.value = detail;
        _logger.d('课程详情已刷新（章节切换后）');
      } catch (e) {
        _logger.e('刷新课程详情失败', error: e);
      }
    } finally {
      isSwitchingChapter = false;
      isLoading.value = false;
    }
  }

  /// 显示章节选择弹窗
  void showChapterSelector(BuildContext context) async {
    // 先刷新课程详情，获取最新的章节进度
    try {
      final detail = await repository.getCourseDetail(courseId.value);
      courseDetail.value = detail;
      _logger.d('打开章节选择器前刷新课程详情');
    } catch (e) {
      _logger.e('刷新课程详情失败', error: e);
    }

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppConstants.radiusLarge),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingLarge,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFE5E5E5), width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '选择章节',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 24),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: chapters.length,
                  padding: const EdgeInsets.all(AppConstants.spacingMedium),
                  itemBuilder: (context, index) {
                    final chapter = chapters[index];
                    final isActive = index == currentChapterIndex.value;
                    final isCompleted =
                        chapter.isCompleted ||
                        (chapter.learningProgress ?? 0) >= 100;
                    final isUnlocked = isChapterUnlocked(index);

                    return GestureDetector(
                      onTap: () {
                        if (isUnlocked) {
                          Navigator.pop(context);
                          // 使用 addPostFrameCallback 确保在弹窗完全关闭后再执行
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            selectChapter(index);
                          });
                        }
                      },
                      child: Opacity(
                        opacity: isUnlocked ? 1.0 : 0.5,
                        child: Container(
                          margin: const EdgeInsets.only(
                            bottom: AppConstants.spacingMedium,
                          ),
                          padding: const EdgeInsets.all(AppConstants.spacingMedium),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFEEF4FF)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusMedium,
                            ),
                            border: Border.all(
                              color: isActive
                                  ? const Color(0xFF3C7DFF)
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      chapter.chapterTitle,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isActive
                                            ? const Color(0xFF3C7DFF)
                                            : const Color(0xFF111827),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: AppConstants.spacingXSmall,
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          formatDuration(chapter.duration),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                        if (chapter.learningProgress != null &&
                                            chapter.learningProgress! > 0) ...[
                                          const SizedBox(
                                            width: AppConstants.spacingMedium,
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal:
                                                  AppConstants.spacingSmall,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFDCEAFE),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              '${chapter.learningProgress!.toInt()}%',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF1D4ED8),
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
                              const SizedBox(width: AppConstants.spacingMedium),
                              if (!isUnlocked)
                                const Icon(
                                  Icons.lock,
                                  color: Color(0xFF9CA3AF),
                                  size: 24,
                                )
                              else if (isCompleted)
                                const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF22C55E),
                                  size: 24,
                                )
                              else if (isActive)
                                const Icon(
                                  Icons.play_circle_filled,
                                  color: Color(0xFF3C7DFF),
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
