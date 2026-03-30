import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/network/api_exception.dart';
import '../../pdf_viewer/pdf_viewer_view.dart';
import '../../common/learning_progress_mixin.dart';

class DocumentLearnController extends GetxController
    with LearningProgressMixin {
  final Logger _logger = Logger();

  // PDF 相关
  final pdfUrl = ''.obs;
  final isLoading = false.obs;

  bool _hasFetchedDetail = false;
  DateTime? _documentOpenTime;

  // PDF Viewer State 引用（用于章节切换时更新）
  dynamic pdfViewerState;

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

        // 如果传递了初始章节索引，使用它；否则自动选择
        if (initialIndex != null &&
            initialIndex >= 0 &&
            initialIndex < chapters.length) {
          currentChapterIndex.value = initialIndex;
        } else {
          selectInitialChapter();
        }

        initializeBaseSeconds();

        // 使用 addPostFrameCallback 确保在第一帧渲染完成后再导航
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _openPdf();
        });
      } else {
        _fetchCourseDetail();
      }
    }
  }

  @override
  void onClose() {
    stopProgressTimer();
    updateOnExit();
    super.onClose();
  }

  /// 获取课程详情
  Future<void> _fetchCourseDetail() async {
    if (isLoading.value || _hasFetchedDetail) return;

    isLoading.value = true;
    try {
      final detail = await repository.getCourseDetail(courseId.value);
      courseDetail.value = detail;
      _hasFetchedDetail = true;
      selectInitialChapter();
      initializeBaseSeconds();

      // 使用 addPostFrameCallback 确保在第一帧渲染完成后再导航
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openPdf();
      });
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

  /// 打开 PDF 文档（记录打开时间）
  Future<void> _openPdf() async {
    if (currentUrl == null || currentUrl!.isEmpty) {
      Get.snackbar('错误', 'PDF 地址为空', snackPosition: SnackPosition.TOP);
      return;
    }

    // 更新 PDF URL
    pdfUrl.value = currentUrl!;

    // 记录文档打开时间（参照 uni 项目逻辑）
    _documentOpenTime = DateTime.now();

    // 启动进度计时器
    startProgressTimer();

    // 使用 Get.to 跳转到 PDF 查看器，传递静态章节信息
    final result = await Get.to(
      () => const PdfViewerView(),
      arguments: {
        'pdfUrl': pdfUrl.value,
        'controller': this,
        'courseName': course?.courseName ?? '',
        'chapterTitle': currentChapter?.chapterTitle ?? '',
        'hasChapters': hasChapters,
      },
    );

    // 如果返回值为 'error'，说明是从错误页面返回的，不处理学习进度
    if (result == 'error') {
      stopProgressTimer();
      _documentOpenTime = null;
      return;
    }

    // PDF 页面正常返回后，处理阅读时长（等待同步完成）
    await _handlePdfReturn();
  }

  /// 处理从 PDF 查看器返回（参照 uni 项目 onShow 逻辑）
  Future<void> _handlePdfReturn() async {
    if (_documentOpenTime == null) return;

    // 计算阅读时长
    final duration = DateTime.now().difference(_documentOpenTime!).inSeconds;
    _logger.d('文档阅读时长: $duration 秒');

    // 停止计时器
    stopProgressTimer();

    // 注意：不需要再累加 duration，因为 elapsedSeconds 已经通过计时器累加了
    // currentBaseLearnedSeconds 在下次进入时会从服务器获取最新值

    // 同步到服务器（等待完成）
    await syncLearningProgress(force: true);

    // 重新获取课程详情，刷新章节数据
    try {
      final detail = await repository.getCourseDetail(courseId.value);
      courseDetail.value = detail;
      _logger.d('课程详情已刷新');
    } catch (e) {
      _logger.e('刷新课程详情失败', error: e);
    }

    // 清除记录
    _documentOpenTime = null;

    // 返回详情页
    Get.back(result: {'updated': true});
  }

  /// 切换章节（参照 uni 项目逻辑）
  Future<void> selectChapter(int index) async {
    if (index == currentChapterIndex.value) return;

    // 检查章节是否已解锁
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

    // 设置切换标志,防止 UI 重建
    isSwitchingChapter = true;

    // 检查是否在 PDF 查看器中
    final currentRoute = Get.currentRoute;
    final isInPdfViewer =
        currentRoute.contains('PdfViewerView') ||
        currentRoute.contains('pdf_viewer');
    _logger.d('当前路由: $currentRoute, 是否在PDF查看器: $isInPdfViewer');

    if (isInPdfViewer) {
      // 在 PDF 查看器中,直接切换章节
      _logger.d('在 PDF 查看器中切换章节');

      // 1. 停止计时器（不需要累加 duration，elapsedSeconds 已经在计时器中累加了）
      stopProgressTimer();

      // 2. 切换章节索引
      currentChapterIndex.value = index;

      // 3. 重置状态
      progressTick = 0;
      elapsedSeconds.value = 0;
      sessionStartTime.value = DateTime.now();
      _documentOpenTime = DateTime.now();

      // 4. 初始化新章节的基础秒数
      initializeBaseSeconds();

      // 5. 重置章节记录状态
      resetChapterRecordState();

      // 6. 启动计时器
      startProgressTimer();

      // 7. 更新 PDF Viewer（直接调用方法，不使用响应式）
      if (currentUrl != null &&
          currentUrl!.isNotEmpty &&
          pdfViewerState != null) {
        _logger.d('更新 PDF URL: $currentUrl');
        final newChapter = chapters[index];
        await pdfViewerState.switchChapter(
          currentUrl!,
          newChapter.chapterTitle,
        );
      }

      // 8. 解除切换标志
      isSwitchingChapter = false;

      // 9. 异步同步进度并刷新课程详情
      Future.microtask(() async {
        await syncLearningProgress(force: true);
        // 刷新课程详情，获取最新的章节数据
        try {
          final detail = await repository.getCourseDetail(courseId.value);
          courseDetail.value = detail;
          _logger.d('课程详情已刷新（章节切换后）');
        } catch (e) {
          _logger.e('刷新课程详情失败', error: e);
        }
      });

      return;
    }

    // 不在 PDF 查看器中的正常流程
    try {
      // 1. 停止计时器
      stopProgressTimer();

      // 2. 切换章节索引
      currentChapterIndex.value = index;
      _logger.d('章节索引已切换: ${currentChapterIndex.value}');

      // 3. 重置所有状态
      progressTick = 0;
      elapsedSeconds.value = 0;
      sessionStartTime.value = null;
      _documentOpenTime = null;

      // 4. 初始化新章节的基础秒数
      initializeBaseSeconds();
      _logger.d('新章节基础秒数: ${currentBaseLearnedSeconds.value}');

      // 5. 重置章节记录状态
      resetChapterRecordState();

      // 6. 更新 PDF URL 并打开
      if (currentUrl == null || currentUrl!.isEmpty) {
        _logger.e('PDF URL 为空，无法切换章节');
        isSwitchingChapter = false;
        return;
      }

      _logger.d('打开新章节 PDF: $currentUrl');
      pdfUrl.value = currentUrl!;

      // 6. 解除切换标志
      isSwitchingChapter = false;

      // 7. 打开 PDF
      await _openPdf();

      // 8. 异步同步之前章节的进度
      Future.microtask(() => syncLearningProgress(force: true));
    } catch (e) {
      _logger.e('切换章节失败', error: e);
      isSwitchingChapter = false;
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
              // 标题栏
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
              // 章节列表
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
                          // 等待 BottomSheet 完全关闭后再切换章节
                          Future.delayed(const Duration(milliseconds: 500), () {
                            selectChapter(index);
                          });
                        } else {
                          // 先关闭 BottomSheet,再显示提示
                          Navigator.pop(context);
                          Future.delayed(const Duration(milliseconds: 300), () {
                            Get.snackbar(
                              '提示',
                              '请先完成前面的章节',
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: const Color(0xFFFEF3C7),
                              colorText: const Color(0xFF92400E),
                            );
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
                                  : isUnlocked
                                  ? Colors.transparent
                                  : const Color(0xFFE5E7EB),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (!isUnlocked)
                                          const Padding(
                                            padding: EdgeInsets.only(
                                              right: AppConstants.spacingSmall,
                                            ),
                                            child: Icon(
                                              Icons.lock_outline,
                                              size: 16,
                                              color: Color(0xFF9CA3AF),
                                            ),
                                          ),
                                        Expanded(
                                          child: Text(
                                            chapter.chapterTitle,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: isActive
                                                  ? const Color(0xFF3C7DFF)
                                                  : isUnlocked
                                                  ? const Color(0xFF111827)
                                                  : const Color(0xFF9CA3AF),
                                            ),
                                          ),
                                        ),
                                      ],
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
