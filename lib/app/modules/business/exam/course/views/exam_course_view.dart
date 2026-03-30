import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/exam_course_controller.dart';
import '../widgets/exam_notice_banner.dart';
import '../widgets/training_course_carousel.dart';
import '../widgets/notice_list_item.dart';
import '../widgets/learning_progress_card.dart';

class ExamCourseView extends StatelessWidget {
  const ExamCourseView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExamCourseController>();

    return Scaffold(
      appBar: const CommonAppBar(title: '课程学习', showLeading: false),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // 正在学习的课程卡片
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppConstants.spacingMedium,
                        left: AppConstants.spacingMedium,
                        right: AppConstants.spacingMedium,
                      ),
                      child: Obx(() {
                        final course = controller.lastLearningCourse.value;
                        if (course != null) {
                          return LearningProgressCard(
                            title: '正在学习...',
                            courseName: course.title,
                            progress: course.progress ?? 0,
                            onContinue: controller.continueLearning,
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                    ),
                  ),

                  // 考试通知横幅
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingMedium,
                      ),
                      child: Obx(
                        () => ExamNoticeBanner(
                          count: controller.pendingExamCount.value,
                          onTap: controller.goToExam,
                        ),
                      ),
                    ),
                  ),

                  // 培训课程区域
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingMedium,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(AppConstants.spacingMedium),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMedium,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionTitle(
                              title: '培训课程',
                              marginBottom: AppConstants.spacingXSmall,
                              trailing: GestureDetector(
                                onTap: controller.viewMoreCourses,
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '查看更多',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF3C9CFF),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      size: 18,
                                      color: Color(0xFF3C9CFF),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(
                                top: AppConstants.spacingXSmall,
                                bottom: AppConstants.spacingMedium,
                              ),
                              child: Text(
                                '每天5分钟,轻松获得学习证明',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF999999),
                                ),
                              ),
                            ),
                            Obx(() {
                              final courses = controller.trainingCourses
                                  .toList();
                              return TrainingCourseCarousel(
                                courses: courses,
                                onCourseTap: controller.startCourse,
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 搜索栏 - 吸顶
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SearchBarDelegate(
                      child: Container(
                        color: const Color(0xFFF5F5F5),
                        padding: const EdgeInsets.all(AppConstants.spacingMedium),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusMedium,
                            ),
                          ),
                          child: Obx(() {
                            String hintText;
                            switch (controller.currentTabIndex.value) {
                              case 0:
                                hintText = '请输入通知公告名称';
                                break;
                              case 1:
                                hintText = '请输入政策法规名称';
                                break;
                              case 2:
                                hintText = '请输入常见问题';
                                break;
                              default:
                                hintText = '请输入通知公告名称';
                            }
                            return CommonSearchBar(
                              hintText: hintText,
                              backgroundColor: Colors.transparent,
                              actionBackgroundColor: const Color(0xFF3C9CFF),
                              actionTextColor: Colors.white,
                              iconColor: const Color(0xFF999999),
                              textColor: const Color(0xFF333333),
                              hintTextColor: const Color(0xFF999999),
                              onSearch: controller.searchNotice,
                              borderRadius: AppConstants.spacingMedium,
                            );
                          }),
                        ),
                      ),
                    ),
                  ),

                  // Tab 栏 - 吸顶
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarDelegate(
                      tabBar: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingMedium,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(AppConstants.radiusMedium),
                          ),
                          border: Border(
                            bottom: BorderSide(
                              color: Color(0xFFEEEEEE),
                              width: 1,
                            ),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppConstants.radiusMedium),
                          ),
                          child: TabBar(
                            controller: controller.tabController,
                            labelColor: const Color(0xFF3C9CFF),
                            unselectedLabelColor: const Color(0xFF666666),
                            indicatorColor: const Color(0xFF3C9CFF),
                            indicatorWeight: 2,
                            labelStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            unselectedLabelStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                            ),
                            tabs: const [
                              Tab(text: '通知公告'),
                              Tab(text: '政策法规'),
                              Tab(text: '常见问题'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 通知列表
                  Obx(() {
                    if (controller.isLoading.value &&
                        controller.noticeList.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          height: 300,
                          margin: const EdgeInsets.fromLTRB(
                            AppConstants.spacingMedium,
                            0,
                            AppConstants.spacingMedium,
                            AppConstants.spacingMedium,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(
                                AppConstants.radiusMedium,
                              ),
                            ),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF3C9CFF),
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    if (controller.noticeList.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          height: 300,
                          margin: const EdgeInsets.fromLTRB(
                            AppConstants.spacingMedium,
                            0,
                            AppConstants.spacingMedium,
                            AppConstants.spacingMedium,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(
                                AppConstants.radiusMedium,
                              ),
                            ),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 64,
                                  color: Color(0xFFCCCCCC),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  '暂无数据',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF999999),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }

                    return SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(
                          AppConstants.spacingMedium,
                          0,
                          AppConstants.spacingMedium,
                          AppConstants.spacingMedium,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(AppConstants.radiusMedium),
                          ),
                        ),
                        child: Column(
                          children: [
                            ...controller.noticeList.map((notice) {
                              return NoticeListItem(
                                notice: notice,
                                onTap: () =>
                                    controller.viewNoticeDetail(notice),
                              );
                            }),
                            // 加载更多指示器
                            if (controller.hasMore.value)
                              Builder(
                                builder: (context) {
                                  Future.microtask(() => controller.loadMore());
                                  return const Padding(
                                    padding: EdgeInsets.all(
                                      AppConstants.spacingLarge,
                                    ),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Color(0xFF3C9CFF),
                                            ),
                                      ),
                                    ),
                                  );
                                },
                              )
                            else
                              const Padding(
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
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 搜索栏吸顶代理
class _SearchBarDelegate extends SliverPersistentHeaderDelegate {

  _SearchBarDelegate({required this.child});
  final Widget child;

  @override
  double get minExtent => 72; // 增加高度以完全遮挡

  @override
  double get maxExtent => 72;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: maxExtent, child: child);
  }

  @override
  bool shouldRebuild(_SearchBarDelegate oldDelegate) {
    return false;
  }
}

// Tab 栏吸顶代理
class _TabBarDelegate extends SliverPersistentHeaderDelegate {

  _TabBarDelegate({required this.tabBar});
  final Widget tabBar;

  @override
  double get minExtent => 48;

  @override
  double get maxExtent => 48;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: maxExtent, child: tabBar);
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) {
    return false;
  }
}
