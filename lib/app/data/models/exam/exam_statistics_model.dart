/// 考试统计模型
class ExamStatistics {
  final int totalCourses; // 总课程数
  final int learningCourses; // 学习中的课程数
  final int completedCourses; // 已完成的课程数
  final int pendingExams; // 待参加考试数
  final int completedExams; // 已参加考试数

  ExamStatistics({
    required this.totalCourses,
    required this.learningCourses,
    required this.completedCourses,
    required this.pendingExams,
    required this.completedExams,
  });

  factory ExamStatistics.fromJson(Map<String, dynamic> json) {
    return ExamStatistics(
      totalCourses: json['totalCourses'] as int? ?? 0,
      learningCourses: json['learningCourses'] as int? ?? 0,
      completedCourses: json['completedCourses'] as int? ?? 0,
      pendingExams: json['pendingExams'] as int? ?? 0,
      completedExams: json['completedExams'] as int? ?? 0,
    );
  }

  /// 计算学习进度百分比
  int get learningProgress {
    if (totalCourses == 0) return 0;
    return ((completedCourses / totalCourses) * 100).round();
  }

  /// 计算考试完成进度百分比
  int get examProgress {
    final totalExams = pendingExams + completedExams;
    if (totalExams == 0) return 0;
    return ((completedExams / totalExams) * 100).round();
  }
}
