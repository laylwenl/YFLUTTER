import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../data/models/exam/exam_list_model.dart';
import '../../../../../data/models/exam/exam_record_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../dictionary/controllers/dictionary_controller.dart';
import '../../../../dictionary/models/dictionary_model.dart';

class ExamTestController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final ExamRepository _repository = ExamRepository();
  final DictionaryController _dictionaryController =
      Get.find<DictionaryController>();

  // Tab控制器
  late TabController tabController;
  final currentTabIndex = 0.obs;

  // 用户学时
  final userCredits = 0.obs;

  // 字典选项缓存
  final employeeLevelOptions = <DictionaryOption>[].obs;
  final difficultyLevelOptions = <DictionaryOption>[].obs;

  // 考试列表
  final examList = <ExamListItem>[].obs;
  final isLoadingExam = false.obs;
  final isLoadingMoreExam = false.obs;
  final hasMoreExam = true.obs;
  int _examPageNum = 1;
  final int _pageSize = AppConstants.defaultPageSize;

  // 考试记录列表
  final recordList = <ExamRecord>[].obs;
  final isLoadingRecord = false.obs;
  final isLoadingMoreRecord = false.obs;
  final hasMoreRecord = true.obs;
  int _recordPageNum = 1;
  String _searchKeyword = '';

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(_handleTabChange);

    // 初始加载
    _loadDictionaries();
    fetchUserCredits();
    fetchExamList();
  }

  /// 加载字典数据
  Future<void> _loadDictionaries() async {
    try {
      final results = await Future.wait([
        _dictionaryController.getDictionaryOptions('EMPLOYEE_LEVEL'),
        _dictionaryController.getDictionaryOptions('DIFFICULTY_LEVEL'),
      ]);
      employeeLevelOptions.value = results[0];
      difficultyLevelOptions.value = results[1];
    } catch (e) {
      // 静默失败
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  /// Tab切换处理
  void _handleTabChange() {
    // 使用 indexIsChanging 来过滤动画过程中的多次触发
    if (!tabController.indexIsChanging) {
      final newIndex = tabController.index;
      // 检查是否真的切换了（与上次不同）
      if (newIndex != currentTabIndex.value) {
        currentTabIndex.value = newIndex;

        // 切换到考试列表时强制刷新
        if (newIndex == 0) {
          fetchExamList(isRefresh: true);
        }
        // 切换到考试记录时加载数据
        else if (newIndex == 1) {
          fetchRecordList(isRefresh: true);
        }
      }
    }
  }

  /// 获取用户学时
  Future<void> fetchUserCredits() async {
    try {
      final credits = await _repository.getUserCredits();
      userCredits.value = credits;
    } catch (e) {
      // 静默失败
    }
  }

  /// 获取考试列表
  Future<void> fetchExamList({bool isRefresh = false}) async {
    if (isRefresh) {
      _examPageNum = 1;
      hasMoreExam.value = true;
      examList.clear();
    }

    if (!hasMoreExam.value && !isRefresh) {
      return;
    }

    if (_examPageNum == 1) {
      isLoadingExam.value = true;
    } else {
      isLoadingMoreExam.value = true;
    }

    try {
      final result = await _repository.getExamList(
        pageNum: _examPageNum,
        pageSize: _pageSize,
      );

      if (_examPageNum == 1) {
        examList.value = result.list;
      } else {
        examList.addAll(result.list);
      }

      // 计算是否还有更多数据
      final loadedCount = examList.length;
      hasMoreExam.value = loadedCount < result.total;

      // 只有当还有更多数据时才增加页码
      if (hasMoreExam.value) {
        _examPageNum++;
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取考试列表失败，请稍后重试');
    } finally {
      isLoadingExam.value = false;
      isLoadingMoreExam.value = false;
    }
  }

  /// 加载更多考试
  void loadMoreExam() {
    if (hasMoreExam.value && !isLoadingMoreExam.value) {
      fetchExamList();
    }
  }

  /// 获取考试记录列表
  Future<void> fetchRecordList({bool isRefresh = false}) async {
    if (isRefresh) {
      _recordPageNum = 1;
      hasMoreRecord.value = true;
      recordList.clear();
    }

    if (!hasMoreRecord.value && !isRefresh) {
      return;
    }

    if (_recordPageNum == 1) {
      isLoadingRecord.value = true;
    } else {
      isLoadingMoreRecord.value = true;
    }

    try {
      final result = await _repository.getExamRecords(
        pageNum: _recordPageNum,
        pageSize: _pageSize,
        examName: _searchKeyword.isEmpty ? null : _searchKeyword,
      );

      final records = result.list
          .map((e) => ExamRecord.fromJson(e as Map<String, dynamic>))
          .toList();

      if (_recordPageNum == 1) {
        recordList.value = records;
      } else {
        recordList.addAll(records);
      }

      // 计算是否还有更多数据
      final loadedCount = recordList.length;
      hasMoreRecord.value = loadedCount < result.total;

      // 只有当还有更多数据时才增加页码
      if (hasMoreRecord.value) {
        _recordPageNum++;
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取考试记录失败，请稍后重试');
    } finally {
      isLoadingRecord.value = false;
      isLoadingMoreRecord.value = false;
    }
  }

  /// 加载更多考试记录
  void loadMoreRecord() {
    if (hasMoreRecord.value && !isLoadingMoreRecord.value) {
      fetchRecordList();
    }
  }

  /// 搜索考试记录
  Future<void> searchRecord(String keyword) async {
    _searchKeyword = keyword;
    await fetchRecordList(isRefresh: true);
  }

  /// 点击考试项
  void handleExamClick(ExamListItem item) {
    final examInfo = item.examInfo;
    final userExam = item.userExam;

    // 检查考试次数是否已用完（最多考 maxAttempts 次）
    final attemptNo = userExam?.attemptNo ?? 0;
    final maxAttempts = examInfo.maxAttempts ?? 0;
    if (attemptNo >= maxAttempts) {
      Get.snackbar('提示', '考试次数已用完');
      return;
    }

    // 检查考试状态：仅考试中(1)、阅卷中(2)不允许进入，其余均可进入
    final status = userExam?.status ?? 0;
    if (status == 1 || status == 2) {
      final statusText = status == 1 ? '考试中' : '阅卷中';
      Get.snackbar('提示', statusText);
      return;
    }

    // 检查用户学时是否达标
    if (userCredits.value < 40) {
      final dialogContext = Get.context!;
      BrnDialogManager.showConfirmDialog(
        dialogContext,
        title: '提示',
        message:
            '您好，您的累计学时不足40个，暂不符合考试条件。\n\n'
            '请先返回【课程中心】完成剩余课程学习，待学时达标后再进行考试操作。',
        cancel: '我知道了',
        confirm: '继续学习',
        onConfirm: () {
          Navigator.of(dialogContext, rootNavigator: true).pop();
          // 跳转到课程列表
          Get.toNamed(Routes.COURSE_LIST);
        },
        onCancel: () {
          Navigator.of(dialogContext, rootNavigator: true).pop();
        },
      );
      return;
    }

    // 跳转到考试规则页面
    Get.toNamed(
      Routes.EXAM_RULES,
      arguments: {'examData': item, 'userCredits': userCredits.value},
    );
  }

  /// 查看考试记录详情
  void viewRecordDetail(ExamRecord record) {
    Get.toNamed(
      '/business/exam/detail',
      arguments: {'examId': record.examId, 'paperId': record.paperId},
    );
  }

  /// 获取考试状态文本
  String getExamStatusText(ExamListItem item) {
    final examInfo = item.examInfo;
    final userExam = item.userExam;
    final attemptNo = userExam?.attemptNo ?? 0;
    final maxAttempts = examInfo.maxAttempts ?? 0;
    final status = userExam?.status ?? 0;

    // 检查是否已过期
    if (item.isExpired) {
      return '已过期';
    }

    // 最多考 maxAttempts 次
    if (attemptNo >= maxAttempts) {
      return '次数已用完';
    }
    if (status == 0 || status == 3) {
      return '去考试';
    }
    if (status == 1) {
      return '考试中';
    }
    if (status == 2) {
      return '阅卷中';
    }
    return '去考试';
  }

  /// 获取考试状态类型
  String getExamStatusType(ExamListItem item) {
    final userExam = item.userExam;
    final status = userExam?.status ?? 0;

    if (status == 1) {
      return 'warning';
    }
    if (status == 2 || status == 3) {
      return 'success';
    }
    return 'primary';
  }

  /// 判断是否可以点击考试
  /// 次数未用完时：仅「考试中(1)」「阅卷中(2)」不可点击，其余（含状态异常等）均可点击
  bool canClickExam(ExamListItem item) {
    final examInfo = item.examInfo;
    final userExam = item.userExam;
    final attemptNo = userExam?.attemptNo ?? 0;
    final maxAttempts = examInfo.maxAttempts ?? 0;
    final status = userExam?.status ?? 0;

    // 检查是否已过期
    if (item.isExpired) {
      return false;
    }

    // 最多考 maxAttempts 次
    if (attemptNo >= maxAttempts) {
      return false;
    }
    // 只有考试中、阅卷中不可点击；未开始(0)、已完成(3)、以及异常/未知状态均可点击
    if (status == 1 || status == 2) {
      return false;
    }
    return true;
  }

  /// 获取考试描述信息
  String getExamDesc(ExamListItem item) {
    final examInfo = item.examInfo;
    final parts = <String>[];

    // 匹配人员层级（支持多个值，逗号分隔）
    if (examInfo.employeeLevel != null && examInfo.employeeLevel!.isNotEmpty) {
      final employeeLevel = _matchDictionaryLabels(
        examInfo.employeeLevel!,
        employeeLevelOptions,
        examInfo.employeeLevelName ?? '',
      );
      if (employeeLevel.isNotEmpty) {
        parts.add(employeeLevel);
      }
    }

    // 匹配难度等级（单个值）
    if (examInfo.difficultyLevel != null) {
      final difficultyLevel = _matchDictionaryLabel(
        examInfo.difficultyLevel.toString(),
        difficultyLevelOptions,
        examInfo.difficultyLevelName ?? '',
      );
      if (difficultyLevel.isNotEmpty) {
        parts.add(difficultyLevel);
      }
    }

    return parts.join(' · ');
  }

  /// 匹配单个字典标签
  String _matchDictionaryLabel(
    String value,
    List<DictionaryOption> options,
    String fallback,
  ) {
    if (value.isEmpty) return fallback;

    final matched = options.firstWhere(
      (item) => item.value == value,
      orElse: () => DictionaryOption(label: '', value: ''),
    );

    return matched.label.isNotEmpty ? matched.label : fallback;
  }

  /// 匹配多个字典标签（逗号分隔）
  String _matchDictionaryLabels(
    String valueStr,
    List<DictionaryOption> options,
    String fallback,
  ) {
    if (valueStr.isEmpty) return fallback;

    // 分割多个值
    final codes = valueStr
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    if (codes.isEmpty) return fallback;

    // 匹配每个值
    final names = codes
        .map(
          (code) => options
              .firstWhere(
                (item) => item.value == code,
                orElse: () => DictionaryOption(label: code, value: code),
              )
              .label,
        )
        .where((label) => label.isNotEmpty)
        .toList();

    if (names.isNotEmpty) {
      return names.join('、');
    }

    return fallback.isNotEmpty ? fallback : valueStr;
  }
}
