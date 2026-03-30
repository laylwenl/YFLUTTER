/// 考试结果详情模型
class ExamResultDetail {

  ExamResultDetail({required this.examInfo, required this.paperInfo});

  factory ExamResultDetail.fromJson(Map<String, dynamic> json) {
    return ExamResultDetail(
      examInfo: ExamResultInfo.fromJson(
        json['examInfo'] as Map<String, dynamic>,
      ),
      paperInfo: PaperResultInfo.fromJson(
        json['paperInfo'] as Map<String, dynamic>,
      ),
    );
  }
  final ExamResultInfo examInfo;
  final PaperResultInfo paperInfo;
}

/// 考试信息
class ExamResultInfo {

  ExamResultInfo({
    required this.id,
    required this.examName,
    this.examDesc,
    this.passScore,
    this.examDuration,
    this.maxAttempts,
  });

  factory ExamResultInfo.fromJson(Map<String, dynamic> json) {
    return ExamResultInfo(
      id: json['id'] as int,
      examName: json['examName'] as String? ?? '',
      examDesc: json['examDesc'] as String?,
      passScore: _toDouble(json['passScore']),
      examDuration: json['examDuration'] as int?,
      maxAttempts: json['maxAttempts'] as int?,
    );
  }
  final int id;
  final String examName;
  final String? examDesc;
  final double? passScore;
  final int? examDuration;
  final int? maxAttempts;

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

/// 试卷结果信息
class PaperResultInfo {

  PaperResultInfo({
    required this.paperId,
    required this.paperName,
    required this.paperNo,
    required this.questions, this.startTime,
    this.endTime,
    this.totalScore,
  });

  factory PaperResultInfo.fromJson(Map<String, dynamic> json) {
    return PaperResultInfo(
      paperId: json['id'] as int? ?? json['paperId'] as int,
      paperName: json['paperName'] as String? ?? '',
      paperNo: json['paperNo'] as int? ?? 1,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      totalScore: _toDouble(json['totalScore']),
      questions:
          (json['questions'] as List<dynamic>?)
              ?.map(
                (e) => QuestionResultItem.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }
  final int paperId;
  final String paperName;
  final int paperNo;
  final String? startTime;
  final String? endTime;
  final double? totalScore;
  final List<QuestionResultItem> questions;

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

/// 题目结果项
class QuestionResultItem {

  QuestionResultItem({
    required this.questionId,
    required this.questionType,
    required this.questionTypeName,
    required this.questionContent,
    required this.isCorrect, required this.options, this.analysis,
    this.answer,
    this.score,
    this.userAnswer,
  });

  factory QuestionResultItem.fromJson(Map<String, dynamic> json) {
    return QuestionResultItem(
      questionId: json['questionId'] as int,
      questionType: json['questionType'] as String? ?? '',
      questionTypeName: json['questionTypeName'] as String? ?? '',
      questionContent: json['questionContent'] as String? ?? '',
      analysis: json['analysis'] as String?,
      answer: json['answer'] as String?,
      score: _toDouble(json['score']),
      userAnswer: json['userAnswer'] as String?,
      isCorrect: json['isCorrect'] as int? ?? 0,
      options:
          (json['options'] as List<dynamic>?)
              ?.map((e) => QuestionOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
  final int questionId;
  final String questionType;
  final String questionTypeName;
  final String questionContent;
  final String? analysis;
  final String? answer;
  final double? score;
  final String? userAnswer;
  final int isCorrect;
  final List<QuestionOption> options;

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// 获取正确答案
  String get correctAnswer {
    final codes = options
        .where((opt) => opt.isCorrect == 1)
        .map((opt) => opt.optionCode)
        .join('');
    return codes.isNotEmpty ? codes : (answer ?? '');
  }

  /// 是否答错
  bool get isWrong {
    return isCorrect != 1 && (userAnswer ?? '') != correctAnswer;
  }
}

/// 题目选项
class QuestionOption {

  QuestionOption({
    required this.id,
    required this.optionContent,
    required this.optionCode,
    required this.isCorrect,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      id: json['id'] as int,
      optionContent: json['optionContent'] as String? ?? '',
      optionCode: json['optionCode'] as String? ?? '',
      isCorrect: json['isCorrect'] as int? ?? 0,
    );
  }
  final int id;
  final String optionContent;
  final String optionCode;
  final int isCorrect;
}
