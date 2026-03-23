import '../../core/network/api_response.dart';
import '../models/exam_model.dart';
import '../models/exam/exam_list_model.dart';
import '../models/exam/exam_paper_model.dart';
import '../models/exam/exam_statistics_model.dart';
import '../providers/exam_provider.dart';

/// 考试仓库
class ExamRepository {
  final ExamProvider _provider = ExamProvider();

  /// 获取考试统计
  Future<ExamStatistics> getExamStatistics() async {
    return await _provider.getExamStatistics();
  }

  /// 获取考试列表
  Future<PageData<ExamListItem>> getExamList({
    required int pageNum,
    required int pageSize,
  }) async {
    return await _provider.getExamList(pageNum: pageNum, pageSize: pageSize);
  }

  /// 获取待考试数量
  Future<PendingExamInfo> getPendingExamCount() async {
    return await _provider.getPendingExamCount();
  }

  /// 获取培训课程列表
  Future<PageData<TrainingCourse>> getTrainingCourses({
    required int pageNum,
    required int pageSize,
    String? keyword,
  }) async {
    return await _provider.getTrainingCourses(
      pageNum: pageNum,
      pageSize: pageSize,
      keyword: keyword,
    );
  }

  /// 获取通知公告列表
  Future<PageData<NoticeAnnouncement>> getNoticeList({
    required int pageNum,
    required int pageSize,
    String? keyword,
    String? type,
  }) async {
    return await _provider.getNoticeList(
      pageNum: pageNum,
      pageSize: pageSize,
      keyword: keyword,
      type: type,
    );
  }

  /// 获取通知详情
  Future<NoticeAnnouncement> getNoticeDetail(int id) async {
    return await _provider.getNoticeDetail(id);
  }

  /// 获取政策法规详情
  Future<NoticeAnnouncement> getPolicyDetail(int id) async {
    return await _provider.getPolicyDetail(id);
  }

  /// 获取正在学习的课程
  Future<TrainingCourse?> getLastLearningCourse() async {
    return await _provider.getLastLearningCourse();
  }

  /// 获取课程分类树
  Future<List<CategoryTreeItem>> getCategoryTree() async {
    return await _provider.getCategoryTree();
  }

  /// 根据分类获取课程列表
  Future<PageData<TrainingCourse>> getCourseListByCategory({
    required int pageNum,
    required int pageSize,
    required String? courseCategory,
    String? courseName,
  }) async {
    return await _provider.getCourseListByCategory(
      pageNum: pageNum,
      pageSize: pageSize,
      courseCategory: courseCategory,
      courseName: courseName,
    );
  }

  /// 获取课程详情（包含章节列表）
  Future<LearningCourseDetail> getCourseDetail(int courseId) async {
    return await _provider.getCourseDetail(courseId);
  }

  /// 创建课程学习记录
  Future<void> createCourseLearning(Map<String, dynamic> payload) async {
    return await _provider.createCourseLearning(payload);
  }

  /// 更新课程学习记录
  Future<void> updateCourseLearning(Map<String, dynamic> payload) async {
    return await _provider.updateCourseLearning(payload);
  }

  /// 创建章节学习记录
  Future<void> createChapterLearning(Map<String, dynamic> payload) async {
    return await _provider.createChapterLearning(payload);
  }

  /// 更新章节学习记录
  Future<void> updateChapterLearning(Map<String, dynamic> payload) async {
    return await _provider.updateChapterLearning(payload);
  }

  /// 获取考试记录列表
  Future<PageData<dynamic>> getExamRecords({
    required int pageNum,
    required int pageSize,
    String? examName,
  }) async {
    return await _provider.getExamRecords(
      pageNum: pageNum,
      pageSize: pageSize,
      examName: examName,
    );
  }

  /// 获取用户学时
  Future<int> getUserCredits() async {
    return await _provider.getUserCredits();
  }

  /// 获取考试结果详情
  Future<Map<String, dynamic>> getExamResult({
    required int examId,
    required int paperId,
  }) async {
    return await _provider.getExamResult(examId: examId, paperId: paperId);
  }

  /// 获取考试试卷详情（含题目）
  Future<ExamPaperDetail> getExamPaper(int examId) async {
    final data = await _provider.getExamPaper(examId);
    return ExamPaperDetail.fromJson(data);
  }

  /// 提交考试答案
  Future<void> submitExamPaper({
    required int examId,
    required int paperId,
    required List<Map<String, dynamic>> answers,
    List<Map<String, dynamic>>? abnormalBehaviors,
  }) async {
    return await _provider.submitExamPaper(
      examId: examId,
      paperId: paperId,
      answers: answers,
      abnormalBehaviors: abnormalBehaviors,
    );
  }

  /// 获取附件列表
  Future<List<AttachmentModel>> getAttachments({
    required int category,
    required int relatedId,
  }) async {
    return await _provider.getAttachments(
      category: category,
      relatedId: relatedId,
    );
  }

  /// 获取附件下载地址
  String getAttachmentDownloadUrl(String fileId) {
    return _provider.getAttachmentDownloadUrl(fileId);
  }

  /// 下载附件并打开
  Future<Map<String, dynamic>> downloadAttachment({
    required String fileId,
    required String fileName,
  }) async {
    return await _provider.downloadAttachment(
      fileId: fileId,
      fileName: fileName,
    );
  }
}
