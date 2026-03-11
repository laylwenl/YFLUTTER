/// 考试记录模型
class ExamRecord {
  final int id;
  final int examId;
  final int paperId;
  final String examName;
  final String paperName;
  final int paperNo;
  final String startTime;
  final String endTime;
  final int duration;
  final double? score;
  final int isPass;
  final double passScore;

  ExamRecord({
    required this.id,
    required this.examId,
    required this.paperId,
    required this.examName,
    required this.paperName,
    required this.paperNo,
    required this.startTime,
    required this.endTime,
    required this.duration,
    this.score,
    required this.isPass,
    required this.passScore,
  });

  factory ExamRecord.fromJson(Map<String, dynamic> json) {
    return ExamRecord(
      id: json['id'] as int,
      examId: json['examId'] as int,
      paperId: json['paperId'] as int,
      examName: json['examName'] as String? ?? '',
      paperName: json['paperName'] as String? ?? '',
      paperNo: json['paperNo'] as int? ?? 1,
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      duration: json['duration'] as int? ?? 0,
      score: _toDouble(json['score']),
      isPass: json['isPass'] as int? ?? 0,
      passScore: _toDouble(json['passScore']) ?? 0,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// 获取考试次数标签
  String get attemptLabel => '第${paperNo}次考试';

  /// 是否通过
  bool get isPassed => score != null && score! >= passScore && passScore > 0;

  /// 通过状态文本
  String get passText => score == null ? '阅卷中' : (isPassed ? '已通过' : '未通过');
}
