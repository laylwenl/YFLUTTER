import 'dart:async';
import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/exam/exam_list_model.dart';
import '../../../../../data/models/exam/exam_paper_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../../../../routes/app_pages.dart';
import '../../common/exam_lifecycle_mixin.dart';
import '../../test/controllers/exam_test_controller.dart';

class ExamPaperController extends GetxController
    with WidgetsBindingObserver, ExamLifecycleMixin {
  final ExamRepository _repository = ExamRepository();

  final Rx<ExamListItem?> examData = Rx<ExamListItem?>(null);
  final RxInt examIdInt = RxInt(0);
  final RxInt paperIdInt = RxInt(0);
  final RxList<QuestionItem> questions = RxList<QuestionItem>([]);
  final RxInt currentIndex = RxInt(0);
  final RxMap<int, List<String>> answers = RxMap<int, List<String>>({});
  final RxInt _remainingSeconds = RxInt(0);
  final loadingPaper = false.obs;
  final submitting = false.obs;
  final RxBool isTimeWarning = RxBool(false);

  // ==================== Mixin 抽象成员实现 ====================
  @override
  int get examId => examIdInt.value;

  @override
  int get paperId => paperIdInt.value;

  @override
  bool get hasSubmitted => _hasAutoSubmitted;

  @override
  int get remainingSeconds => _remainingSeconds.value;

  @override
  List<Map<String, dynamic>> get abnormalBehaviors => _abnormalBehaviors;

  @override
  void recordAbnormalBehavior(String type, String description) {
    _abnormalBehaviors.add({
      'type': type,
      'description': description,
      'timestamp': DateTime.now().toIso8601String(),
      'currentQuestion': currentIndex.value + 1,
    });
  }

  @override
  void showMessage(String title, String message, {bool isError = false}) {
    final color = isError ? const Color(0xFFEF4444) : const Color(0xFF22C55E);
    final icon = isError ? Icons.error : Icons.check_circle;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: color,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: Icon(icon, color: Colors.white),
    );
  }

  @override
  int get unansweredCount => (totalQuestions.value - answeredCount.value).clamp(
    0,
    totalQuestions.value,
  );

  Timer? _timer;
  Timer? _answerSaveTimer;
  bool _hasAutoSubmitted = false;

  final List<Map<String, dynamic>> _abnormalBehaviors = [];
  final int _backgroundCount = 0;
  final int _disconnectCount = 0;

  @override
  void onInit() {
    super.onInit();
    initExamLifecycle();
    _startPeriodicAnswerSave();
    _initExamData();
  }

  @override
  void onClose() {
    // 页面销毁时，如果还没提交，立即尝试自动交卷
    if (!_hasAutoSubmitted && examIdInt.value > 0 && paperIdInt.value > 0) {
      // 使用 Future.microtask 确保在 dispose 之前执行
      Future.microtask(() async {
        try {
          await performAutoSubmit('页面销毁');
        } catch (e) {
          // 静默失败，不影响页面关闭
        }
      });
    }

    disposeExamLifecycle();
    _stopTimer();
    _answerSaveTimer?.cancel();
    super.onClose();
  }

  void _startPeriodicAnswerSave() {
    _answerSaveTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _saveAnswersToLocal();
    });
  }

  Future<void> _saveAnswersToLocal() async {
    // 使用 SharedPreferences 保存答案
  }

  Future<void> _initExamData() async {
    // 从 Arguments 读取考试数据
    final args = Get.arguments as Map<String, dynamic>?;
    if (args == null || args['examData'] == null) {
      Get.snackbar('错误', '未找到考试信息');
      await Future.delayed(const Duration(milliseconds: 800));
      Get.back();
      return;
    }

    examData.value = args['examData'] as ExamListItem;
    examIdInt.value = args['examId'] as int? ?? examData.value!.examInfo.id;
    _remainingSeconds.value = (examData.value!.examInfo.examDuration ?? 0) * 60;

    _startTimer();
    await fetchPaperQuestions();
  }

  Future<void> fetchPaperQuestions() async {
    loadingPaper.value = true;
    try {
      final data = await _repository.getExamPaper(examIdInt.value);
      paperIdInt.value = data.id;
      questions.value = _normalizeFetchedQuestions(data.questions);
    } catch (e) {
      Get.snackbar('错误', '获取试题失败');
      questions.value = [];
    } finally {
      loadingPaper.value = false;
    }
  }

  List<QuestionItem> _normalizeFetchedQuestions(List<QuestionItem> list) {
    return list.map((item) {
      final options = [...item.options];
      options.sort((a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0));
      return item.copyWith(options: options);
    }).toList();
  }

  Rx<QuestionItem?> get currentQuestion {
    if (currentIndex.value >= 0 && currentIndex.value < questions.length) {
      return Rx<QuestionItem?>(questions[currentIndex.value]);
    }
    return Rx<QuestionItem?>(null);
  }

  Map<String, int> get typeStats {
    final stats = {'single': 0, 'multi': 0, 'judge': 0, 'essay': 0};
    for (final q in questions) {
      final type = _normalizeType(q);
      stats[type] = (stats[type] ?? 0) + 1;
    }
    return stats;
  }

  RxInt get totalQuestions => RxInt(questions.length);

  RxInt get answeredCount {
    final count = answers.values.where((item) => item.isNotEmpty).length;
    return RxInt(count);
  }

  RxString get countdownText {
    return RxString(_formatTime(_remainingSeconds.value));
  }

  RxString get examTitle {
    return RxString(examData.value?.examInfo.examName ?? '考试中');
  }

  String _normalizeType(QuestionItem question) {
    final type = question.questionType.toLowerCase();
    final name = question.questionTypeName;
    if (type.contains('multi') || name.contains('多选')) return 'multi';
    if (type.contains('judge') || name.contains('判断')) return 'judge';
    if (type.contains('essay') ||
        type.contains('text') ||
        name.contains('简述') ||
        name.contains('问答')) {
      return 'essay';
    }
    return 'single';
  }

  List<String> getCurrentAnswer(int questionId) {
    return answers[questionId] ?? [];
  }

  void handleSelect(QuestionOption option, QuestionItem question) {
    final qid = question.questionId;
    final type = _normalizeType(question);
    final key = option.id.toString();
    final current = getCurrentAnswer(qid);

    if (type == 'multi') {
      if (current.contains(key)) {
        answers[qid] = current.where((item) => item != key).toList();
      } else {
        answers[qid] = [...current, key];
      }
    } else {
      answers[qid] = [key];
    }

    _saveAnswersToLocal();
  }

  void handleEssayInput(String value, int questionId) {
    answers[questionId] = value.isNotEmpty ? [value] : [];
    _saveAnswersToLocal();
  }

  void goPrev() {
    if (currentIndex.value > 0) {
      currentIndex.value -= 1;
    }
  }

  void goNext() {
    if (currentIndex.value < questions.length - 1) {
      currentIndex.value += 1;
    }
  }

  void _startTimer() {
    _stopTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds.value <= 0) {
        _stopTimer();
        _handleTimeoutSubmit();
        return;
      }
      _remainingSeconds.value -= 1;

      if (_remainingSeconds.value <= 600) {
        isTimeWarning.value = !isTimeWarning.value;
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _handleTimeoutSubmit() {
    if (_hasAutoSubmitted) return;
    Get.snackbar('提示', '考试时间已到，自动提交');
    Future.delayed(const Duration(milliseconds: 500), () {
      performAutoSubmit('考试时间已到');
    });
  }

  Future<bool> handleBack() async {
    if (_hasAutoSubmitted) return true;
    return await handleBackPress();
  }

  void handleSubmit() {
    if (_hasAutoSubmitted) return;

    final un = unansweredCount;

    String warningText = '';
    if (_backgroundCount > 0 || _disconnectCount > 0) {
      warningText = '\n\n检测到异常行为：';
      if (_backgroundCount > 0) {
        warningText += '\n• 切换后台 $_backgroundCount 次';
      }
      if (_disconnectCount > 0) {
        warningText += '\n• 网络断开 $_disconnectCount 次';
      }
      warningText += '\n\n这些记录将一并提交。';
    }

    final content = un > 0
        ? '您还有 $un 题未答，确认要提交考试吗？提交后将无法修改答案。$warningText'
        : '确认要提交考试吗？提交后将无法修改答案。$warningText';

    final dialogContext = Get.context!;
    BrnDialogManager.showConfirmDialog(
      dialogContext,
      title: '确认提交考试',
      message: content,
      cancel: '继续作答',
      confirm: '确认提交',
      onConfirm: () {
        Navigator.of(dialogContext, rootNavigator: true).pop();
        submitPaper();
      },
      onCancel: () {
        Navigator.of(dialogContext, rootNavigator: true).pop();
      },
    );
  }

  @override
  Future<void> submitPaper() async {
    if (examIdInt.value == 0 || paperIdInt.value == 0) {
      Get.snackbar('错误', '试卷信息缺失');
      throw Exception('试卷信息缺失');
    }
    if (questions.isEmpty) {
      Get.snackbar('错误', '题目未加载完成，请稍后重试');
      throw Exception('题目未加载完成');
    }
    if (submitting.value || _hasAutoSubmitted) {
      if (_hasAutoSubmitted) throw Exception('已经提交过');
      return;
    }

    _hasAutoSubmitted = true;
    submitting.value = true;
    try {
      await _repository.submitExamPaper(
        examId: examIdInt.value,
        paperId: paperIdInt.value,
        answers: _buildAnswerPayload(),
        abnormalBehaviors: _abnormalBehaviors,
      );
      _stopTimer();
      Get.snackbar('成功', '已提交');
      await Future.delayed(const Duration(milliseconds: 800));

      // 返回到考试首页，并刷新考试列表
      Get.until((route) => route.settings.name == Routes.EXAM_HOME);

      // 刷新考试列表数据
      try {
        final examTestController = Get.find<ExamTestController>();
        examTestController.fetchExamList(isRefresh: true);
      } catch (e) {
        // Controller 可能不存在，忽略
      }
    } catch (e) {
      _hasAutoSubmitted = false;
      Get.snackbar('错误', '提交失败，请重试');
      rethrow; // 重新抛出异常，让调用者知道提交失败
    } finally {
      submitting.value = false;
    }
  }

  /// 构建答案payload：所有题目都提交，未作答的传空字符串（与手动提交、后端要求一致）
  List<Map<String, dynamic>> _buildAnswerPayload() {
    final List<Map<String, dynamic>> list = [];
    for (final q in questions) {
      final ans = getCurrentAnswer(q.questionId);
      // 未作答传空字符串，与手动提交保持一致，避免后端 400
      final answerStr = ans.isNotEmpty
          ? (_normalizeType(q) == 'multi' ? ans.join(',') : ans[0])
          : '';
      list.add({'questionId': q.questionId, 'userAnswer': answerStr});
    }
    return list;
  }

  void onPageHide() {
    // 页面隐藏时不需要额外处理，逻辑在 didChangeAppLifecycleState 中统一处理
  }

  void onPageShow() {
    // 页面显示时不需要额外处理，逻辑在 didChangeAppLifecycleState 中统一处理
  }
}
