import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../../../../routes/app_pages.dart';
import '../../main/controllers/exam_main_controller.dart';
import '../../../../../core/utils/app_logger.dart';

class ExamCourseController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final ExamRepository _repository = ExamRepository();

  // Tab控制器
  late TabController tabController;
  final currentTabIndex = 0.obs;

  // 待考试数量
  final pendingExamCount = 0.obs;

  // 正在学习的课程
  final Rx<TrainingCourse?> lastLearningCourse = Rx<TrainingCourse?>(null);
  final isLoadingLastCourse = false.obs;

  // 培训课程列表
  final trainingCourses = <TrainingCourse>[].obs;

  // 通知公告列表
  final noticeList = <NoticeAnnouncement>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  int _pageNum = 1;
  final int _pageSize = 10;
  String _searchKeyword = '';
  String _currentNoticeType = 'notice'; // notice, policy, faq

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(_handleTabChange);

    fetchLastLearningCourse();
    fetchPendingExamCount();
    fetchTrainingCourses();
    fetchNoticeList();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  /// Tab切换处理
  void _handleTabChange() {
    if (tabController.indexIsChanging) {
      currentTabIndex.value = tabController.index;

      // 根据tab切换通知类型
      switch (tabController.index) {
        case 0:
          _currentNoticeType = 'notice';
          break;
        case 1:
          _currentNoticeType = 'policy';
          break;
        case 2:
          _currentNoticeType = 'faq';
          break;
      }

      // 重新加载数据
      fetchNoticeList(isRefresh: true);
    }
  }

  /// 获取正在学习的课程
  Future<void> fetchLastLearningCourse() async {
    if (isLoadingLastCourse.value) return;

    isLoadingLastCourse.value = true;
    try {
      final response = await _repository.getLastLearningCourse();
      lastLearningCourse.value = response;
    } catch (e, stackTrace) {
      // 静默失败，没有正在学习的课程
      AppLogger.e('获取失败: $e', error: e, stackTrace: stackTrace);
      lastLearningCourse.value = null;
    } finally {
      isLoadingLastCourse.value = false;
    }
  }

  /// 获取待考试数量
  Future<void> fetchPendingExamCount() async {
    try {
      final result = await _repository.getPendingExamCount();
      pendingExamCount.value = result.count;
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e, stackTrace) {
      // 静默失败
    }
  }

  /// 获取培训课程列表
  Future<void> fetchTrainingCourses() async {
    try {
      final result = await _repository.getTrainingCourses(
        pageNum: 1,
        pageSize: 5,
      );
      trainingCourses.value = result.list;
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e, stackTrace) {
      // 静默失败
    }
  }

  /// 获取通知公告列表
  Future<void> fetchNoticeList({bool isRefresh = false}) async {
    if (isRefresh) {
      _pageNum = 1;
      hasMore.value = true;
    }

    if (!hasMore.value && !isRefresh) {
      return;
    }

    if (_pageNum == 1) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    try {
      final result = await _repository.getNoticeList(
        pageNum: _pageNum,
        pageSize: _pageSize,
        keyword: _searchKeyword.isEmpty ? null : _searchKeyword,
        type: _currentNoticeType,
      );

      if (isRefresh) {
        noticeList.value = result.list;
      } else {
        noticeList.addAll(result.list);
      }

      final loadedCount = noticeList.length;
      hasMore.value = loadedCount < result.total;

      if (hasMore.value) {
        _pageNum++;
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e, stackTrace) {
      Get.snackbar('错误', '获取列表失败，请稍后重试');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// 搜索通知
  Future<void> searchNotice(String keyword) async {
    _searchKeyword = keyword;
    _pageNum = 1;
    hasMore.value = true;
    await fetchNoticeList(isRefresh: true);
  }

  /// 加载更多
  void loadMore() {
    if (hasMore.value && !isLoadingMore.value) {
      fetchNoticeList();
    }
  }

  /// 继续学习
  void continueLearning() {
    if (lastLearningCourse.value != null) {
      // 跳转到课程详情页
      Get.toNamed(
        Routes.COURSE_DETAIL,
        arguments: {'courseId': lastLearningCourse.value!.id},
      )?.then((_) {
        // 返回后刷新正在学习的课程
        fetchLastLearningCourse();
      });
    }
  }

  /// 跳转到立即考试
  void goToExam() {
    // 切换到考试页面（索引1）
    final mainController = Get.find<ExamMainController>();
    mainController.changeTab(1);
  }

  /// 查看更多课程
  void viewMoreCourses() {
    Get.toNamed(Routes.COURSE_LIST);
  }

  /// 开始学习课程
  void startCourse(TrainingCourse course) {
    // 跳转到课程详情页
    Get.toNamed(Routes.COURSE_DETAIL, arguments: {'courseId': course.id})?.then(
      (_) {
        // 返回后刷新列表
        fetchLastLearningCourse();
        fetchTrainingCourses();
      },
    );
  }

  /// 查看通知详情
  void viewNoticeDetail(NoticeAnnouncement notice) {
    Get.toNamed(
      Routes.NOTICE_DETAIL,
      arguments: {'id': notice.id, 'type': _currentNoticeType},
    );
  }

  /// 查看更多通知
  void viewMoreNotices() {
    Get.snackbar('提示', '通知列表功能开发中');
  }
}
