import 'package:get/get.dart';
import '../../../../../routes/app_pages.dart';
import '../../course/controllers/exam_course_controller.dart';
import '../../test/controllers/exam_test_controller.dart';
import '../../profile/controllers/exam_profile_controller.dart';

/// 考试系统主控制器 - 管理底部导航
class ExamMainController extends GetxController {
  final currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // 从路由参数获取初始索引
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['initialIndex'] != null) {
      currentIndex.value = args['initialIndex'] as int;
    }
  }

  /// 切换Tab
  void changeTab(int index) {
    if (index == 3) {
      // 退出 - 返回企业侧首页
      Get.offAllNamed(Routes.BUSINESS_HOME);
      return;
    }

    // 如果点击的不是当前 tab，则切换并强制刷新
    if (index != currentIndex.value) {
      currentIndex.value = index;

      // 根据索引刷新对应的页面
      switch (index) {
        case 0:
          // 课程中心 - 刷新课程列表
          try {
            final courseController = Get.find<ExamCourseController>();
            courseController.fetchTrainingCourses();
          } catch (e) {
            // Controller 可能不存在
          }
          break;
        case 1:
          // 考试中心 - 刷新考试列表
          try {
            final testController = Get.find<ExamTestController>();
            testController.fetchExamList(isRefresh: true);
          } catch (e) {
            // Controller 可能不存在
          }
          break;
        case 2:
          // 我的 - 刷新个人信息
          try {
            final profileController = Get.find<ExamProfileController>();
            profileController.fetchData();
          } catch (e) {
            // Controller 可能不存在
          }
          break;
      }
    }
  }
}
