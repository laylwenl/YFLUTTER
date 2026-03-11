import 'package:get/get.dart';
import '../../course/controllers/exam_course_controller.dart';
import '../../test/controllers/exam_test_controller.dart';
import '../../profile/controllers/exam_profile_controller.dart';
import '../controllers/exam_main_controller.dart';

/// 考试系统主绑定 - 同时初始化三个子页面的控制器
class ExamMainBinding extends Bindings {
  @override
  void dependencies() {
    // 主控制器
    Get.lazyPut<ExamMainController>(() => ExamMainController());

    // 三个子页面的控制器
    Get.lazyPut<ExamCourseController>(() => ExamCourseController());
    Get.lazyPut<ExamTestController>(() => ExamTestController());
    Get.lazyPut<ExamProfileController>(() => ExamProfileController());
  }
}
