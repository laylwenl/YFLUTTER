import 'package:get/get.dart';
import '../controllers/exam_profile_controller.dart';

class ExamProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamProfileController>(() => ExamProfileController());
  }
}
