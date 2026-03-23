import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/exam_model.dart';
import '../models/exam/exam_list_model.dart';
import '../models/exam/exam_statistics_model.dart';

/// 考试相关数据提供者
class ExamProvider {
  final _dio = DioClient.instance.dio;

  /// 获取考试统计
  Future<ExamStatistics> getExamStatistics() async {
    final response = await _dio.get('/exam/user/statistics');
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return ExamStatistics.fromJson(apiResponse.data ?? {});
  }

  /// 获取考试列表
  Future<PageData<ExamListItem>> getExamList({
    required int pageNum,
    required int pageSize,
  }) async {
    final response = await _dio.get(
      '/exam/user-exam/list',
      queryParameters: {'pageNum': pageNum, 'pageSize': pageSize},
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return PageData.fromJsonSafe(
      apiResponse.data,
      (json) => ExamListItem.fromJson(json),
    );
  }

  /// 获取待考试数量
  Future<PendingExamInfo> getPendingExamCount() async {
    final response = await _dio.get('/exam/user/statistics');
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    // 从统计数据中提取待考试数量
    final data = apiResponse.data ?? {};
    return PendingExamInfo(count: data['pendingExams'] as int? ?? 0);
  }

  /// 获取培训课程列表
  Future<PageData<TrainingCourse>> getTrainingCourses({
    required int pageNum,
    required int pageSize,
    String? keyword,
  }) async {
    final response = await _dio.get(
      '/exam/user/learning/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (keyword != null && keyword.isNotEmpty) 'courseName': keyword,
      },
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return PageData.fromJsonSafe(
      apiResponse.data,
      (json) => TrainingCourse.fromJson(json),
    );
  }

  /// 获取通知公告列表
  Future<PageData<NoticeAnnouncement>> getNoticeList({
    required int pageNum,
    required int pageSize,
    String? keyword,
    String? type, // notice, policy, faq
  }) async {
    // 常见问题暂时没有接口，返回空数据
    if (type == 'faq') {
      print('⚠️ 常见问题暂无接口，返回空数据');
      return PageData<NoticeAnnouncement>(
        list: [],
        total: 0,
        pageNum: pageNum,
        pageSize: pageSize,
      );
    }

    // 根据type选择不同的API端点
    String endpoint;
    switch (type) {
      case 'policy':
        endpoint = '/exam/user/regulation/list';
        break;
      case 'notice':
      default:
        endpoint = '/exam/user/announcement/list';
        break;
    }

    print('📡 调用通知列表 API: $endpoint (type=$type)');
    final response = await _dio.get(
      endpoint,
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (keyword != null && keyword.isNotEmpty) 'title': keyword,
      },
    );

    print('📦 通知列表响应: ${response.data}');
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );

    final pageData = PageData.fromJsonSafe(
      apiResponse.data,
      (json) => NoticeAnnouncement.fromJson(json),
    );

    print('✅ 解析成功: ${pageData.list.length} 条数据');
    return pageData;
  }

  /// 获取通知详情
  Future<NoticeAnnouncement> getNoticeDetail(int id) async {
    final response = await _dio.get(
      '/exam/user/announcement/info',
      queryParameters: {'announcementId': id},
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return NoticeAnnouncement.fromJson(apiResponse.data ?? {});
  }

  /// 获取政策法规详情
  Future<NoticeAnnouncement> getPolicyDetail(int id) async {
    final response = await _dio.get(
      '/exam/user/regulation/info',
      queryParameters: {'regulationId': id},
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return NoticeAnnouncement.fromJson(apiResponse.data ?? {});
  }

  /// 获取正在学习的课程
  Future<TrainingCourse?> getLastLearningCourse() async {
    try {
      print('📡 调用 API: /exam/user/course/last');
      final response = await _dio.get('/exam/user/course/last');
      print('📦 原始响应: ${response.data}');

      // 直接检查 response.data 的结构
      if (response.data == null) {
        print('⚠️ response.data 为 null');
        return null;
      }

      final responseData = response.data as Map<String, dynamic>;
      final code = responseData['code'] as int?;
      final data = responseData['data'];

      print('✅ API 响应成功: code=$code');

      if (data == null) {
        print('⚠️ data 为 null，用户暂无学习记录');
        return null;
      }

      print('📋 解析数据: $data');
      final course = TrainingCourse.fromJson(data as Map<String, dynamic>);
      print('✅ 课程解析成功: ${course.title}, 进度: ${course.progress}%');
      return course;
    } catch (e, stackTrace) {
      print('❌ 获取正在学习的课程失败: $e');
      print('📍 堆栈: $stackTrace');
      return null;
    }
  }

  /// 获取课程分类树
  Future<List<CategoryTreeItem>> getCategoryTree() async {
    final response = await _dio.get('/exam/user/learning/category/tree');
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as List<dynamic>,
    );

    final list = apiResponse.data ?? [];
    return list
        .map((e) => CategoryTreeItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 根据分类获取课程列表
  Future<PageData<TrainingCourse>> getCourseListByCategory({
    required int pageNum,
    required int pageSize,
    required String? courseCategory,
    String? courseName,
  }) async {
    final response = await _dio.get(
      '/exam/user/learning/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (courseCategory != null && courseCategory.isNotEmpty)
          'courseCategory': courseCategory,
        if (courseName != null && courseName.isNotEmpty)
          'courseName': courseName,
      },
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return PageData.fromJsonSafe(
      apiResponse.data,
      (json) => TrainingCourse.fromJson(json),
    );
  }

  /// 获取课程详情（包含章节列表）
  Future<LearningCourseDetail> getCourseDetail(int courseId) async {
    final response = await _dio.get('/exam/user/learning/$courseId');
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );

    // 调试日志
    print('📦 课程详情 API 响应: ${apiResponse.data}');

    if (apiResponse.data == null) {
      throw Exception('课程详情数据为空');
    }

    try {
      final detail = LearningCourseDetail.fromJson(apiResponse.data!);
      print('✅ 课程详情解析成功: ${detail.course.courseName}');
      print('📚 章节数量: ${detail.chapters.length}');
      return detail;
    } catch (e, stackTrace) {
      print('❌ 课程详情解析失败: $e');
      print('📍 堆栈: $stackTrace');
      rethrow;
    }
  }

  /// 创建课程学习记录
  Future<void> createCourseLearning(Map<String, dynamic> payload) async {
    await _dio.post('/exam/user/learning', data: payload);
  }

  /// 更新课程学习记录
  Future<void> updateCourseLearning(Map<String, dynamic> payload) async {
    await _dio.put('/exam/user/learning', data: payload);
  }

  /// 创建章节学习记录
  Future<void> createChapterLearning(Map<String, dynamic> payload) async {
    await _dio.post('/exam/user/chapters/learning', data: payload);
  }

  /// 更新章节学习记录
  Future<void> updateChapterLearning(Map<String, dynamic> payload) async {
    await _dio.put('/exam/user/chapters/learning', data: payload);
  }

  /// 获取考试记录列表
  Future<PageData<dynamic>> getExamRecords({
    required int pageNum,
    required int pageSize,
    String? examName,
  }) async {
    final response = await _dio.get(
      '/exam/user-exam/records',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (examName != null && examName.isNotEmpty) 'examName': examName,
      },
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return PageData.fromJsonSafe(apiResponse.data, (json) => json);
  }

  /// 获取用户学时
  Future<int> getUserCredits() async {
    final response = await _dio.get('/exam/user/statistics/credits');
    final apiResponse = ApiResponse.fromJson(response.data, (json) => json);
    return apiResponse.data as int? ?? 0;
  }

  /// 获取考试结果详情
  /// 获取考试结果详情
  Future<Map<String, dynamic>> getExamResult({
    required int examId,
    required int paperId,
  }) async {
    final response = await _dio.get(
      '/exam/user-paper/result',
      queryParameters: {'examId': examId, 'paperId': paperId},
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) =>
          json != null ? json as Map<String, dynamic> : <String, dynamic>{},
    );
    return apiResponse.data ?? {};
  }

  /// 获取考试试卷详情（含题目）
  Future<Map<String, dynamic>> getExamPaper(int examId) async {
    final response = await _dio.get('/exam/user-paper/$examId');
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as Map<String, dynamic>,
    );
    return apiResponse.data ?? {};
  }

  /// 提交考试答案
  Future<void> submitExamPaper({
    required int examId,
    required int paperId,
    required List<Map<String, dynamic>> answers,
    List<Map<String, dynamic>>? abnormalBehaviors,
  }) async {
    // 构建基础payload - 与Uni-app保持一致
    final payload = {'examId': examId, 'paperId': paperId, 'answers': answers};

    // 调试日志：打印完整的请求payload
    print('📤 提交考试答案 - 请求体:');
    print('  examId: $examId');
    print('  paperId: $paperId');
    print('  answers 数量: ${answers.length}');
    print('  abnormalBehaviors: ${abnormalBehaviors?.length ?? 0}');
    print('  完整 payload: $payload');

    await _dio.post('/exam/user-paper/submit', data: payload);
  }

  /// 获取附件列表
  Future<List<AttachmentModel>> getAttachments({
    required int category,
    required int relatedId,
  }) async {
    final response = await _dio.get(
      '/exam/attachment/list',
      queryParameters: {'category': category, 'relatedId': relatedId},
    );
    final apiResponse = ApiResponse.fromJson(
      response.data,
      (json) => json as List<dynamic>,
    );
    final list = apiResponse.data ?? [];
    return list
        .map((e) => AttachmentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// 获取附件下载地址
  String getAttachmentDownloadUrl(String fileId) {
    return '/file/download/$fileId';
  }

  /// 下载附件（不自动打开）
  Future<Map<String, dynamic>> downloadAttachment({
    required String fileId,
    required String fileName,
  }) async {
    try {
      // 获取下载目录
      Directory? directory;
      if (Platform.isAndroid) {
        // Android 使用外部存储目录
        directory = await getExternalStorageDirectory();
      } else {
        // iOS 使用应用文档目录
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        return {'success': false, 'message': '无法获取存储目录'};
      }

      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);

      // 检查文件是否已存在
      if (await file.exists()) {
        return {'success': true, 'filePath': filePath, 'alreadyExists': true};
      }

      // 文件不存在，开始下载
      final response = await _dio.get(
        '/file/download/$fileId',
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: false,
          validateStatus: (status) {
            return status! < 500;
          },
        ),
      );

      if (response.statusCode == 200) {
        // 写入文件
        await file.writeAsBytes(response.data);

        return {'success': true, 'filePath': filePath, 'alreadyExists': false};
      }
      return {'success': false, 'message': '下载失败，状态码: ${response.statusCode}'};
    } catch (e) {
      print('下载附件失败: $e');
      return {'success': false, 'message': '下载失败: $e'};
    }
  }
}
