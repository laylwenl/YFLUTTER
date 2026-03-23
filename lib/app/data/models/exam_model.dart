/// 考试相关模型
library;

/// 附件模型
class AttachmentModel {
  final int attachmentId;
  final String? fileId;
  final String fileName;
  final String? displayName;
  final int? fileSize;
  final String? fileType;
  final String? suffix;
  final String? url;
  final String? fileUrl;
  final String? description;
  final int category;
  final String relatedId;

  AttachmentModel({
    required this.attachmentId,
    this.fileId,
    required this.fileName,
    this.displayName,
    this.fileSize,
    this.fileType,
    this.suffix,
    this.url,
    this.fileUrl,
    this.description,
    required this.category,
    required this.relatedId,
  });

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(
      attachmentId: json['attachmentId'] as int? ?? 0,
      fileId: json['fileId'] as String?,
      fileName: json['fileName'] as String? ?? '',
      displayName: json['displayName'] as String?,
      fileSize: json['fileSize'] as int?,
      fileType: json['fileType'] as String?,
      suffix: json['suffix'] as String?,
      url: json['url'] as String?,
      fileUrl: json['fileUrl'] as String?,
      description: json['description'] as String?,
      category: json['category'] as int? ?? 0,
      relatedId: json['relatedId']?.toString() ?? '',
    );
  }
}

/// 待考试信息
class PendingExamInfo {
  final int count;

  PendingExamInfo({required this.count});

  factory PendingExamInfo.fromJson(Map<String, dynamic> json) {
    return PendingExamInfo(count: json['count'] as int? ?? 0);
  }
}

/// 培训课程模型
class TrainingCourse {
  final int id;
  final String title;
  final String? description;
  final String? coverImage;
  final int? duration; // 时长（秒）
  final int? progress; // 学习进度（0-100）
  final String? category;
  final String? createTime;
  final String? courseCode;
  final int? totalDuration;
  final int? creditHours; // 学时
  final String? courseTypeName; // 课程类型名称

  TrainingCourse({
    required this.id,
    required this.title,
    this.description,
    this.coverImage,
    this.duration,
    this.progress,
    this.category,
    this.createTime,
    this.courseCode,
    this.totalDuration,
    this.creditHours,
    this.courseTypeName,
  });

  factory TrainingCourse.fromJson(Map<String, dynamic> json) {
    // 处理正在学习的课程返回（/exam/user/course/last）
    if (json.containsKey('courseName') && json.containsKey('courseInfo')) {
      final courseInfo = json['courseInfo'] as Map<String, dynamic>?;
      return TrainingCourse(
        id: json['courseId'] != null
            ? int.tryParse(json['courseId'].toString()) ?? 0
            : 0,
        title: json['courseName'] as String? ?? '',
        description: courseInfo?['description'] as String?,
        coverImage: courseInfo?['imageUrl'] as String?,
        duration: json['learningDuration'] as int?,
        progress: json['learningProgress'] as int?,
        category: courseInfo?['courseCategoryName'] as String?,
        createTime: json['createTime'] as String?,
        courseCode: json['courseCode'] as String?,
        totalDuration: json['totalDuration'] as int?,
        creditHours: json['creditHours'] as int?,
        courseTypeName: json['courseTypeName'] as String?,
      );
    }

    // 处理课程列表返回（/exam/user/learning/list）
    return TrainingCourse(
      id: json['courseId'] as int? ?? json['id'] as int,
      title: json['courseName'] as String? ?? '',
      description: json['courseDescription'] as String?,
      coverImage: json['courseImageUrl'] as String?,
      duration: json['courseTotalDuration'] as int?,
      progress: json['learningProgress'] as int?,
      category: json['courseCategoryName'] as String?,
      createTime: json['createTime'] as String?,
      courseCode: json['courseCode'] as String?,
      totalDuration: json['courseTotalDuration'] as int?,
      creditHours: json['creditHours'] as int?,
      courseTypeName: json['courseTypeName'] as String?,
    );
  }
}

/// 通知公告模型
class NoticeAnnouncement {
  final int id;
  final String title;
  final String? content;
  final String? coverImage;
  final int? readCount;
  final String? publishTime;
  final String? publishDate;
  final String type; // notice: 通知公告, policy: 政策法规, faq: 常见问题
  final String? publisher; // 发布单位

  NoticeAnnouncement({
    required this.id,
    required this.title,
    this.content,
    this.coverImage,
    this.readCount,
    this.publishTime,
    this.publishDate,
    required this.type,
    this.publisher,
  });

  factory NoticeAnnouncement.fromJson(Map<String, dynamic> json) {
    return NoticeAnnouncement(
      id:
          json['announcementId'] as int? ??
          json['regulationId'] as int? ??
          json['id'] as int? ??
          0,
      title: json['title'] as String? ?? '',
      content: json['content'] as String?,
      coverImage: json['imageUrl'] as String? ?? json['thumbnail'] as String?,
      readCount: json['readCount'] as int?,
      publishTime: json['publishTime'] as String?,
      publishDate: json['publishDate'] as String?,
      type: json['type'] as String? ?? 'notice',
      publisher: json['publisher'] as String?,
    );
  }
}

/// 课程分类树节点
class CategoryTreeItem {
  final String? courseCategory;
  final String? categoryName;
  final String? courseType;
  final String? typeName;
  final int courseCount;
  final List<CategoryTreeItem> children;

  CategoryTreeItem({
    this.courseCategory,
    this.categoryName,
    this.courseType,
    this.typeName,
    required this.courseCount,
    this.children = const [],
  });

  factory CategoryTreeItem.fromJson(Map<String, dynamic> json) {
    return CategoryTreeItem(
      courseCategory: json['courseCategory'] as String?,
      categoryName: json['categoryName'] as String?,
      courseType: json['courseType'] as String?,
      typeName: json['typeName'] as String?,
      courseCount: json['courseCount'] as int? ?? 0,
      children:
          (json['children'] as List<dynamic>?)
              ?.map((e) => CategoryTreeItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

/// 课程章节模型
class LearningChapter {
  final int chapterId;
  final int courseId;
  final String chapterTitle;
  final String duration; // 时长（秒）
  final String url;
  final int sortOrder;
  final String? chapterCreateTime;
  final int? learningRecordId;
  final int? userId;
  final String? learningStartTime;
  final String? lastLearningTime;
  final String? totalLearningDuration; // 已学习时长（秒）
  final int? completionStatus; // 0: 未完成, 1: 已完成
  final String? completionTime;
  final double? learningProgress; // 学习进度（0-100）
  final bool hasStartedLearning;
  final bool isCompleted;

  LearningChapter({
    required this.chapterId,
    required this.courseId,
    required this.chapterTitle,
    required this.duration,
    required this.url,
    required this.sortOrder,
    this.chapterCreateTime,
    this.learningRecordId,
    this.userId,
    this.learningStartTime,
    this.lastLearningTime,
    this.totalLearningDuration,
    this.completionStatus,
    this.completionTime,
    this.learningProgress,
    this.hasStartedLearning = false,
    this.isCompleted = false,
  });

  factory LearningChapter.fromJson(Map<String, dynamic> json) {
    return LearningChapter(
      chapterId: _toInt(json['chapterId']),
      courseId: _toInt(json['courseId']),
      chapterTitle: json['chapterTitle'] as String? ?? '',
      duration: json['duration']?.toString() ?? '0',
      url: json['url'] as String? ?? '',
      sortOrder: _toInt(json['sortOrder']),
      chapterCreateTime: json['chapterCreateTime'] as String?,
      learningRecordId: _toIntOrNull(json['learningRecordId']),
      userId: _toIntOrNull(json['userId']),
      learningStartTime: json['learningStartTime'] as String?,
      lastLearningTime: json['lastLearningTime'] as String?,
      totalLearningDuration: json['totalLearningDuration']?.toString(),
      completionStatus: _toIntOrNull(json['completionStatus']),
      completionTime: json['completionTime'] as String?,
      learningProgress: _toDoubleOrNull(json['learningProgress']),
      hasStartedLearning: json['hasStartedLearning'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  // 辅助方法：安全转换为 int
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  // 辅助方法：安全转换为 int?
  static int? _toIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  // 辅助方法：安全转换为 double?
  static double? _toDoubleOrNull(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

/// 课程详情（包含课程信息和章节列表）
class LearningCourseDetail {
  final LearningCourseItem course;
  final List<LearningChapter> chapters;

  LearningCourseDetail({required this.course, required this.chapters});

  factory LearningCourseDetail.fromJson(Map<String, dynamic> json) {
    return LearningCourseDetail(
      course: LearningCourseItem.fromJson(
        json['course'] as Map<String, dynamic>,
      ),
      chapters:
          (json['chapters'] as List<dynamic>?)
              ?.map((e) => LearningChapter.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

/// 用户课程学习记录（完整版）
class LearningCourseItem {
  final int id;
  final int userId;
  final int courseId;
  final int courseIdFromRecord;
  final String? learningStartTime;
  final String? lastLearningTime;
  final String? totalLearningDuration; // 已学习时长（秒）
  final int completionStatus; // 0: 未完成, 1: 已完成
  final String? completionTime;
  final int? lastChapterId;
  final double learningProgress; // 学习进度（0-100）
  final int isPassed;
  final int trashed;
  final String? createBy;
  final String? createTime;
  final String? updateBy;
  final String? updateTime;
  final String? userName;
  final String courseName;
  final String courseCode;
  final String courseCategory;
  final int? teacherId;
  final String courseType; // 1: 图文类, 2: 视频类
  final int courseTotalDuration; // 课程总时长（秒）
  final int creditHours; // 学时
  final String? courseUrl;
  final String? courseImageUrl;
  final String? courseDescription;
  final int courseLearningCount;
  final String? courseCategoryName;
  final String? courseTypeName;

  LearningCourseItem({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.courseIdFromRecord,
    this.learningStartTime,
    this.lastLearningTime,
    this.totalLearningDuration,
    required this.completionStatus,
    this.completionTime,
    this.lastChapterId,
    required this.learningProgress,
    required this.isPassed,
    required this.trashed,
    this.createBy,
    this.createTime,
    this.updateBy,
    this.updateTime,
    this.userName,
    required this.courseName,
    required this.courseCode,
    required this.courseCategory,
    this.teacherId,
    required this.courseType,
    required this.courseTotalDuration,
    required this.creditHours,
    this.courseUrl,
    this.courseImageUrl,
    this.courseDescription,
    required this.courseLearningCount,
    this.courseCategoryName,
    this.courseTypeName,
  });

  factory LearningCourseItem.fromJson(Map<String, dynamic> json) {
    return LearningCourseItem(
      id: _toInt(json['id']),
      userId: _toInt(json['userId']),
      courseId: _toInt(json['courseId']),
      courseIdFromRecord: _toInt(json['courseIdFromRecord']),
      learningStartTime: json['learningStartTime'] as String?,
      lastLearningTime: json['lastLearningTime'] as String?,
      totalLearningDuration: json['totalLearningDuration']?.toString(),
      completionStatus: _toInt(json['completionStatus']),
      completionTime: json['completionTime'] as String?,
      lastChapterId: _toIntOrNull(json['lastChapterId']),
      learningProgress: _toDouble(json['learningProgress']),
      isPassed: _toInt(json['isPassed']),
      trashed: _toInt(json['trashed']),
      createBy: json['createBy']?.toString(),
      createTime: json['createTime'] as String?,
      updateBy: json['updateBy']?.toString(),
      updateTime: json['updateTime'] as String?,
      userName: json['userName'] as String?,
      courseName: json['courseName'] as String? ?? '',
      courseCode: json['courseCode'] as String? ?? '',
      courseCategory: json['courseCategory']?.toString() ?? '',
      teacherId: _toIntOrNull(json['teacherId']),
      courseType: json['courseType']?.toString() ?? '1',
      courseTotalDuration: _toInt(json['courseTotalDuration']),
      creditHours: _toInt(json['creditHours']),
      courseUrl: json['courseUrl'] as String?,
      courseImageUrl: json['courseImageUrl'] as String?,
      courseDescription: json['courseDescription'] as String?,
      courseLearningCount: _toInt(json['courseLearningCount']),
      courseCategoryName: json['courseCategoryName'] as String?,
      courseTypeName: json['courseTypeName'] as String?,
    );
  }

  // 辅助方法：安全转换为 int
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  // 辅助方法：安全转换为 int?
  static int? _toIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  // 辅助方法：安全转换为 double
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
