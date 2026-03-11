import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../../../../routes/app_pages.dart';

class CourseListController extends GetxController {
  final ExamRepository _repository = ExamRepository();

  // 搜索关键词
  final searchKeyword = ''.obs; // 输入框绑定的值
  final searchName = ''.obs; // 实际用于搜索的关键词
  final TextEditingController searchController = TextEditingController();

  // 分类列表
  final categories = <CategoryTreeItem>[].obs;
  final selectedCategoryIndex = 0.obs;
  final isLoadingCategories = false.obs;

  // 课程列表
  final courseList = <TrainingCourse>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  int _pageNum = 1;
  final int _pageSize = 10;

  @override
  void onInit() {
    super.onInit();
    fetchCategoryTree();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// 获取分类树
  Future<void> fetchCategoryTree() async {
    if (isLoadingCategories.value) return;

    isLoadingCategories.value = true;
    try {
      final result = await _repository.getCategoryTree();
      // 过滤掉"全部课程"
      categories.value = result
          .where((item) => item.categoryName != '全部课程')
          .toList();

      if (categories.isNotEmpty) {
        // 自动加载第一个分类的课程
        fetchCourseList();
      }
    } catch (e) {
      Get.snackbar(
        '错误',
        e is ApiException ? e.message : '加载分类失败',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoadingCategories.value = false;
    }
  }

  /// 获取课程列表
  Future<void> fetchCourseList({bool isRefresh = false}) async {
    if (categories.isEmpty) return;

    if (isRefresh) {
      _pageNum = 1;
      hasMore.value = true;
      courseList.clear();
    }

    if (isLoading.value || isLoadingMore.value) return;

    if (_pageNum == 1) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    try {
      final selectedCategory = categories[selectedCategoryIndex.value];
      final pageData = await _repository.getCourseListByCategory(
        pageNum: _pageNum,
        pageSize: _pageSize,
        courseCategory: selectedCategory.courseCategory,
        courseName: searchName.value.isEmpty ? null : searchName.value,
      );

      if (_pageNum == 1) {
        courseList.value = pageData.list;
      } else {
        courseList.addAll(pageData.list);
      }

      hasMore.value = pageData.hasMore;
      _pageNum++;
    } catch (e) {
      Get.snackbar(
        '错误',
        e is ApiException ? e.message : '加载课程列表失败',
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// 加载更多
  Future<void> loadMore() async {
    if (!hasMore.value || isLoadingMore.value) return;
    await fetchCourseList();
  }

  /// 搜索课程（点击搜索按钮时调用）
  void searchCourse(String keyword) {
    final trimmedKeyword = keyword.trim();
    searchName.value = trimmedKeyword;
    fetchCourseList(isRefresh: true);
  }

  /// 搜索内容变化（输入框内容变化时调用）
  void onSearchChange(String value) {
    searchKeyword.value = value;
  }

  /// 清空搜索
  void clearSearch() {
    searchKeyword.value = '';
    searchName.value = '';
    searchController.clear();
    fetchCourseList(isRefresh: true);
  }

  /// 切换分类
  void changeCategory(int index) {
    if (selectedCategoryIndex.value == index) {
      return;
    }

    selectedCategoryIndex.value = index;
    fetchCourseList(isRefresh: true);
  }

  /// 开始学习课程
  void startCourse(TrainingCourse course) async {
    // 跳转到课程详情页 - 使用 await 等待返回
    await Get.toNamed(Routes.COURSE_DETAIL, arguments: {'courseId': course.id});

    // 详情页返回后，刷新课程列表
    await fetchCourseList(isRefresh: true);
  }
}
