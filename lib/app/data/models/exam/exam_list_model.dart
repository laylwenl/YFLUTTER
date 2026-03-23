/// 考试信息
class ExamInfo {
  final int id;
  final String examName;
  final String? examDesc;
  final String? employeeLevel;
  final String? questionCategory;
  final String? employeeLevelName;
  final int? difficultyLevel;
  final String? difficultyLevelName;
  final int? totalQuestions;
  final int? totalScore;
  final int? examDuration;
  final int? maxAttempts;
  final int? status;
  final String? publishTime;
  final String? deadlineTime;
  final int? passScore;

  ExamInfo({
    required this.id,
    required this.examName,
    this.examDesc,
    this.employeeLevel,
    this.questionCategory,
    this.employeeLevelName,
    this.difficultyLevel,
    this.difficultyLevelName,
    this.totalQuestions,
    this.totalScore,
    this.examDuration,
    this.maxAttempts,
    this.status,
    this.publishTime,
    this.deadlineTime,
    this.passScore,
  });

  factory ExamInfo.fromJson(Map<String, dynamic> json) {
    return ExamInfo(
      id: json['id'] as int,
      examName: json['examName'] as String? ?? '',
      examDesc: json['examDesc'] as String?,
      employeeLevel: json['employeeLevel'] as String?,
      questionCategory: json['questionCategory'] as String?,
      employeeLevelName: json['employeeLevelName'] as String?,
      difficultyLevel: json['difficultyLevel'] as int?,
      difficultyLevelName: json['difficultyLevelName'] as String?,
      totalQuestions: json['totalQuestions'] as int?,
      totalScore: json['totalScore'] as int?,
      examDuration: json['examDuration'] as int?,
      maxAttempts: json['maxAttempts'] as int?,
      status: json['status'] as int?,
      publishTime: json['publishTime'] as String?,
      deadlineTime: json['deadlineTime'] as String?,
      passScore: json['passScore'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'examName': examName,
      'examDesc': examDesc,
      'employeeLevel': employeeLevel,
      'questionCategory': questionCategory,
      'employeeLevelName': employeeLevelName,
      'difficultyLevel': difficultyLevel,
      'difficultyLevelName': difficultyLevelName,
      'totalQuestions': totalQuestions,
      'totalScore': totalScore,
      'examDuration': examDuration,
      'maxAttempts': maxAttempts,
      'status': status,
      'publishTime': publishTime,
      'deadlineTime': deadlineTime,
      'passScore': passScore,
    };
  }
}

/// 用户考试信息
class UserExam {
  final int? id;
  final int? attemptNo;
  final String? firstAttemptTime;
  final String? startTime;
  final String? endTime;
  final String? lastSubmitTime;
  final int? lastPaperId;
  final int? duration;
  final double? score;
  final double? bestScore;
  final int? isPass;
  final int? status;
  final String? remark;

  UserExam({
    this.id,
    this.attemptNo,
    this.firstAttemptTime,
    this.startTime,
    this.endTime,
    this.lastSubmitTime,
    this.lastPaperId,
    this.duration,
    this.score,
    this.bestScore,
    this.isPass,
    this.status,
    this.remark,
  });

  factory UserExam.fromJson(Map<String, dynamic> json) {
    return UserExam(
      id: json['id'] as int?,
      attemptNo: json['attemptNo'] as int?,
      firstAttemptTime: json['firstAttemptTime'] as String?,
      startTime: json['startTime'] as String?,
      endTime: json['endTime'] as String?,
      lastSubmitTime: json['lastSubmitTime'] as String?,
      lastPaperId: json['lastPaperId'] as int?,
      duration: json['duration'] as int?,
      score: _toDouble(json['score']),
      bestScore: _toDouble(json['bestScore']),
      isPass: json['isPass'] as int?,
      status: json['status'] as int?,
      remark: json['remark'] as String?,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'attemptNo': attemptNo,
      'firstAttemptTime': firstAttemptTime,
      'startTime': startTime,
      'endTime': endTime,
      'lastSubmitTime': lastSubmitTime,
      'lastPaperId': lastPaperId,
      'duration': duration,
      'score': score,
      'bestScore': bestScore,
      'isPass': isPass,
      'status': status,
      'remark': remark,
    };
  }
}

/// 考试列表项
class ExamListItem {
  final ExamInfo examInfo;
  final UserExam? userExam;

  ExamListItem({required this.examInfo, this.userExam});

  factory ExamListItem.fromJson(Map<String, dynamic> json) {
    return ExamListItem(
      examInfo: ExamInfo.fromJson(json['examInfo'] as Map<String, dynamic>),
      userExam: json['userExam'] != null
          ? UserExam.fromJson(json['userExam'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'examInfo': examInfo.toJson(), 'userExam': userExam?.toJson()};
  }

  /// 获取考试状态
  ExamStatus get status {
    // userExam 为空表示未参加过考试
    if (userExam == null) return ExamStatus.notStarted;

    final userStatus = userExam!.status;
    final attemptNo = userExam!.attemptNo ?? 0;
    final maxAttempts = examInfo.maxAttempts ?? 0;

    // 如果次数已用完，返回已完成状态
    if (attemptNo >= maxAttempts && maxAttempts > 0) {
      return ExamStatus.completed;
    }

    // 根据后端status判断
    switch (userStatus) {
      case 0:
        return ExamStatus.notStarted;
      case 1:
        return ExamStatus.inProgress;
      case 2:
        return ExamStatus.grading;
      case 3:
        return ExamStatus.completed;
      default:
        // 如果没有status但有分数，说明已完成
        if (userExam!.score != null) {
          return ExamStatus.completed;
        }
        return ExamStatus.notStarted;
    }
  }

  /// 当前考试次数（attemptNo：已考次数）
  int get currentAttemptNo {
    return userExam?.attemptNo ?? 0;
  }

  /// 剩余补考机会（不含本次）
  /// 与uni项目逻辑一致：maxAttempts - attemptNo - 1
  int get remainingAttempts {
    final maxAttempts = examInfo.maxAttempts ?? 0;
    final attemptNo = currentAttemptNo;
    return (maxAttempts - attemptNo - 1).clamp(0, maxAttempts);
  }

  /// 是否可以参加考试
  bool get canTakeExam {
    // 检查是否过期
    if (isExpired) {
      return false;
    }

    // 次数已用完，不能考试
    if (currentAttemptNo >= (examInfo.maxAttempts ?? 0) &&
        (examInfo.maxAttempts ?? 0) > 0) {
      return false;
    }
    // 只有未开始(status=0)和已完成(status=3)可以考试
    return status == ExamStatus.notStarted || status == ExamStatus.completed;
  }

  /// 是否已过期
  bool get isExpired {
    if (examInfo.deadlineTime == null || examInfo.deadlineTime!.isEmpty) {
      return false;
    }
    try {
      final deadline = DateTime.parse(examInfo.deadlineTime!);
      return DateTime.now().isAfter(deadline);
    } catch (e) {
      return false;
    }
  }

  /// 获取按钮文本
  String get buttonText {
    // 已过期
    if (isExpired) {
      return '已过期';
    }

    // 次数已用完
    if (currentAttemptNo >= (examInfo.maxAttempts ?? 0) &&
        (examInfo.maxAttempts ?? 0) > 0) {
      return '次数已用完';
    }

    switch (status) {
      case ExamStatus.notStarted:
        return '去考试';
      case ExamStatus.inProgress:
        return '考试中';
      case ExamStatus.grading:
        return '阅卷中';
      case ExamStatus.completed:
        return '去考试';
    }
  }

  /// 获取按钮类型（primary/success/warning/error）
  String get buttonType {
    switch (status) {
      case ExamStatus.inProgress:
        return 'warning';
      case ExamStatus.grading:
        return 'info';
      case ExamStatus.completed:
        // 如果已经通过，显示success
        if (userExam?.isPass == 1) return 'success';
        return 'primary';
      default:
        return 'primary';
    }
  }
}

/// 考试状态枚举
enum ExamStatus {
  notStarted, // 未开始 (status=0)
  inProgress, // 考试中 (status=1)
  grading, // 阅卷中 (status=2)
  completed, // 已完成 (status=3)
}
