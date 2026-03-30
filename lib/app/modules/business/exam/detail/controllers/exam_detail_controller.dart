import 'package:get/get.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../data/models/exam/exam_result_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../widgets/question_review_card.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/toast_util.dart';

class ExamDetailController extends GetxController {
  final ExamRepository _repository = ExamRepository();

  final isLoading = false.obs;
  final Rx<ExamResultDetail?> resultDetail = Rx<ExamResultDetail?>(null);

  int? examId;
  int? paperId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      examId = args['examId'] as int?;
      paperId = args['paperId'] as int?;
    }
    if (examId != null && paperId != null) {
      fetchExamResult();
    }
  }

  /// 获取考试结果详情
  Future<void> fetchExamResult() async {
    if (examId == null || paperId == null) return;

    isLoading.value = true;
    try {
      final data = await _repository.getExamResult(
        examId: examId!,
        paperId: paperId!,
      );
      resultDetail.value = ExamResultDetail.fromJson(data);
    } on ApiException catch (e) {
      AppLogger.e('API异常: ${e.message}');
      ToastUtil.error(e.message);
    } catch (e, stackTrace) {
      AppLogger.e('获取考试详情失败: $e', error: e, stackTrace: stackTrace);
      ToastUtil.error('获取考试详情失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// 是否通过考试
  bool get isPass {
    final totalScore = resultDetail.value?.paperInfo.totalScore;
    if (totalScore == null) return false;

    final passScore = resultDetail.value?.examInfo.passScore ?? 0;
    return totalScore >= passScore && passScore > 0;
  }

  /// 获取错题列表
  List<WrongQuestionItem> get wrongQuestions {
    final questions = resultDetail.value?.paperInfo.questions ?? [];
    final wrongList = questions.where((item) => item.isWrong).toList();

    return wrongList.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;

      final options = item.options.map((opt) {
        return QuestionOptionDisplay(
          key: opt.optionCode,
          text: opt.optionContent,
        );
      }).toList();

      return WrongQuestionItem(
        order: index + 1,
        typeLabel: item.questionTypeName,
        scoreLabel: item.score != null ? '${item.score}分' : '',
        question: item.questionContent,
        options: options,
        userAnswer: item.userAnswer ?? '',
        correctAnswer: item.correctAnswer,
        analysis: item.analysis ?? '',
      );
    }).toList();
  }

  /// 获取考试次数标签
  String getAttemptLabel(int no) {
    return '第$no次';
  }

  /// 获取信息行数据
  List<InfoRow> get infoRows {
    final exam = resultDetail.value?.examInfo;
    final paper = resultDetail.value?.paperInfo;

    return [
      InfoRow(label: '考试名称', value: exam?.examName ?? '-'),
      InfoRow(
        label: '及格线',
        value: exam?.passScore != null ? '${exam!.passScore}分' : '-',
      ),
      InfoRow(label: '考试次数', value: getAttemptLabel(paper?.paperNo ?? 1)),
      InfoRow(
        label: '考试时长',
        value: exam?.examDuration != null ? '${exam!.examDuration}分钟' : '-',
      ),
      InfoRow(
        label: '最大可考次数',
        value: exam?.maxAttempts != null ? '${exam!.maxAttempts}次' : '-',
      ),
      InfoRow(label: '开始时间', value: paper?.startTime ?? '-'),
      InfoRow(label: '完成时间', value: paper?.endTime ?? '-'),
    ];
  }
}

/// 信息行数据
class InfoRow {

  InfoRow({required this.label, required this.value});
  final String label;
  final String value;
}

/// 错题项
class WrongQuestionItem {

  WrongQuestionItem({
    required this.order,
    required this.typeLabel,
    required this.scoreLabel,
    required this.question,
    required this.options,
    required this.userAnswer,
    required this.correctAnswer,
    required this.analysis,
  });
  final int order;
  final String typeLabel;
  final String scoreLabel;
  final String question;
  final List<QuestionOptionDisplay> options;
  final String userAnswer;
  final String correctAnswer;
  final String analysis;
}
