import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../data/models/exam/exam_list_model.dart';
import '../../../../../data/models/exam/exam_statistics_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../main/controllers/exam_main_controller.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/toast_util.dart';

class ExamProfileController extends GetxController {
  final ExamRepository _repository = ExamRepository();

  // 学习统计
  final statistics = Rxn<ExamStatistics>();
  final isLoadingStatistics = false.obs;

  // 最近学习的课程
  final lastLearningCourse = Rxn<TrainingCourse>();
  final isLoadingLastCourse = false.obs;

  // 考试列表（只显示前2条）
  final examList = <ExamListItem>[].obs;
  final isLoadingExamList = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  /// 获取所有数据
  Future<void> fetchData() async {
    await Future.wait([
      fetchStatistics(),
      fetchLastLearningCourse(),
      fetchExamList(),
    ]);
  }

  /// 获取学习统计
  Future<void> fetchStatistics() async {
    if (isLoadingStatistics.value) return;

    isLoadingStatistics.value = true;
    try {
      final result = await _repository.getExamStatistics();
      statistics.value = result;
    } catch (e, stackTrace) {
      AppLogger.e('获取学习统计失败: $e', error: e, stackTrace: stackTrace);
    } finally {
      isLoadingStatistics.value = false;
    }
  }

  /// 获取最近学习的课程
  Future<void> fetchLastLearningCourse() async {
    if (isLoadingLastCourse.value) return;

    isLoadingLastCourse.value = true;
    try {
      final result = await _repository.getLastLearningCourse();
      lastLearningCourse.value = result;
    } catch (e, stackTrace) {
      AppLogger.e('获取最近学习课程失败: $e', error: e, stackTrace: stackTrace);
    } finally {
      isLoadingLastCourse.value = false;
    }
  }

  /// 获取考试列表（只取前2条）
  Future<void> fetchExamList() async {
    if (isLoadingExamList.value) return;

    isLoadingExamList.value = true;
    try {
      final result = await _repository.getExamList(
        pageNum: AppConstants.defaultPageNum,
        pageSize: 2,
      );
      examList.value = result.list;
    } catch (e, stackTrace) {
      AppLogger.e('获取考试列表失败: $e', error: e, stackTrace: stackTrace);
    } finally {
      isLoadingExamList.value = false;
    }
  }

  /// 跳转到考试列表页面
  void goToExamList() {
    // 切换到考试中心的考试列表 tab（索引1）
    final mainController = Get.find<ExamMainController>();
    mainController.changeTab(1);
  }

  /// 跳转到考试详情
  void goToExamDetail(ExamListItem item) {
    // TODO: 实现跳转到考试详情页面
    ToastUtil.info('考试详情页面待实现');
  }

  /// 格式化时长（秒转小时）
  String formatDuration(dynamic duration) {
    if (duration == null) return '0小时';
    int seconds = 0;
    if (duration is int) {
      seconds = duration;
    } else if (duration is String) {
      seconds = int.tryParse(duration) ?? 0;
    }
    final hours = (seconds / 3600).toStringAsFixed(1);
    return '$hours小时';
  }
}
