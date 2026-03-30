import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/course_list_controller.dart';
import '../widgets/course_list_item.dart';

class CourseListView extends StatelessWidget {
  const CourseListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CourseListController>();

    return Scaffold(
      appBar: const CommonAppBar(title: '课程列表'),
      body: SafeArea(
        child: Column(
          children: [
            // 搜索栏
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingMedium),
              child: CommonSearchBar(
                hintText: '请输入课程名称',
                backgroundColor: Colors.white,
                actionBackgroundColor: const Color(0xFF3C9CFF),
                actionTextColor: Colors.white,
                iconColor: const Color(0xFF999999),
                textColor: const Color(0xFF333333),
                hintTextColor: const Color(0xFF999999),
                onSearch: controller.searchCourse,
                onChange: controller.onSearchChange,
                onClear: controller.clearSearch,
                borderRadius: 20,
                height: 40,
              ),
            ),

            // 左右分栏布局
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 左侧分类列表
                  Container(
                    width: 100,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: Color(0xFFE5E5E5), width: 1),
                      ),
                    ),
                    child: Obx(() {
                      if (controller.isLoadingCategories.value) {
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF3C9CFF),
                            ),
                          ),
                        );
                      }

                      final selectedIndex =
                          controller.selectedCategoryIndex.value;

                      return ListView.builder(
                        itemCount: controller.categories.length,
                        itemBuilder: (context, index) {
                          final category = controller.categories[index];
                          final isSelected = selectedIndex == index;

                          return GestureDetector(
                            onTap: () => controller.changeCategory(index),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFF0F7FF)
                                    : Colors.white,
                                border: Border(
                                  left: BorderSide(
                                    color: isSelected
                                        ? const Color(0xFF3C9CFF)
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Text(
                                category.categoryName ?? '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected
                                      ? const Color(0xFF3C9CFF)
                                      : const Color(0xFF323233),
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),

                  // 右侧课程列表
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Color(0xFFE5E5E5), width: 1),
                        ),
                      ),
                      child: Obx(() {
                        if (controller.isLoading.value &&
                            controller.courseList.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF3C9CFF),
                              ),
                            ),
                          );
                        }

                        if (controller.courseList.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.school_outlined,
                                  size: 64,
                                  color: Color(0xFFCCCCCC),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  '暂无课程',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF999999),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(AppConstants.spacingMedium),
                          itemCount:
                              controller.courseList.length +
                              (controller.hasMore.value ? 1 : 1),
                          itemBuilder: (context, index) {
                            if (index == controller.courseList.length) {
                              if (controller.hasMore.value) {
                                Future.microtask(() => controller.loadMore());
                                return const Padding(
                                  padding: EdgeInsets.all(
                                    AppConstants.spacingLarge,
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF3C9CFF),
                                      ),
                                    ),
                                  ),
                                );
                              } else {
                                return const Padding(
                                  padding: EdgeInsets.all(
                                    AppConstants.spacingLarge,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '没有更多了',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF999999),
                                      ),
                                    ),
                                  ),
                                );
                              }
                            }

                            final course = controller.courseList[index];
                            return CourseListItem(
                              course: course,
                              onTap: () => controller.startCourse(course),
                            );
                          },
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
