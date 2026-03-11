/// 试卷详情模型
class ExamPaperDetail {
  final int id;
  final int examId;
  final int? paperNo;
  final String? paperName;
  final String? startTime;
  final int? status;
  final List<QuestionItem> questions;

  ExamPaperDetail({
    required this.id,
    required this.examId,
    this.paperNo,
    this.paperName,
    this.startTime,
    this.status,
    required this.questions,
  });

  factory ExamPaperDetail.fromJson(Map<String, dynamic> json) {
    return ExamPaperDetail(
      id: json['id'] as int? ?? json['paperId'] as int? ?? 0,
      examId: json['examId'] as int? ?? 0,
      paperNo: json['paperNo'] as int?,
      paperName: json['paperName'] as String?,
      startTime: json['startTime'] as String?,
      status: json['status'] as int?,
      questions:
          (json['questions'] as List<dynamic>?)
              ?.map((e) => QuestionItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  int get paperId => id;
}

/// 题目项
class QuestionItem {
  final int questionId;
  final String questionType;
  final String questionTypeName;
  final String questionContent;
  final String? analysis;
  final String? answer;
  final double? score;
  final String? userAnswer;
  final double? userScore;
  final int isCorrect;
  final List<QuestionOption> options;

  QuestionItem({
    required this.questionId,
    required this.questionType,
    required this.questionTypeName,
    required this.questionContent,
    this.analysis,
    this.answer,
    this.score,
    this.userAnswer,
    this.userScore,
    required this.isCorrect,
    required this.options,
  });

  factory QuestionItem.fromJson(Map<String, dynamic> json) {
    return QuestionItem(
      questionId: json['questionId'] as int? ?? 0,
      questionType: json['questionType'] as String? ?? 'single',
      questionTypeName: json['questionTypeName'] as String? ?? '单选题',
      questionContent: json['questionContent'] as String? ?? '',
      analysis: json['analysis'] as String?,
      answer: json['answer'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      userAnswer: json['userAnswer'] as String?,
      userScore: (json['userScore'] as num?)?.toDouble(),
      isCorrect: json['isCorrect'] as int? ?? 0,
      options:
          (json['options'] as List<dynamic>?)
              ?.map((e) => QuestionOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  QuestionItem copyWith({
    int? questionId,
    String? questionType,
    String? questionTypeName,
    String? questionContent,
    String? analysis,
    String? answer,
    double? score,
    String? userAnswer,
    double? userScore,
    int? isCorrect,
    List<QuestionOption>? options,
  }) {
    return QuestionItem(
      questionId: questionId ?? this.questionId,
      questionType: questionType ?? this.questionType,
      questionTypeName: questionTypeName ?? this.questionTypeName,
      questionContent: questionContent ?? this.questionContent,
      analysis: analysis ?? this.analysis,
      answer: answer ?? this.answer,
      score: score ?? this.score,
      userAnswer: userAnswer ?? this.userAnswer,
      userScore: userScore ?? this.userScore,
      isCorrect: isCorrect ?? this.isCorrect,
      options: options ?? this.options,
    );
  }
}

/// 题目选项
class QuestionOption {
  final int id;
  final String optionContent;
  final String optionCode;
  final int isCorrect;
  final int? sortOrder;

  QuestionOption({
    required this.id,
    required this.optionContent,
    required this.optionCode,
    required this.isCorrect,
    this.sortOrder,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      id: json['id'] as int? ?? 0,
      optionContent: json['optionContent'] as String? ?? '',
      optionCode: json['optionCode'] as String? ?? '',
      isCorrect: json['isCorrect'] as int? ?? 0,
      sortOrder: json['sortOrder'] as int?,
    );
  }
}
