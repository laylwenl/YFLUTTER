import 'package:get/get.dart';
import '../controllers/exam_course_controller.dart';

class ExamCourseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamCourseController>(() => ExamCourseController());
  }
}
