import 'package:get/get.dart';
import '../controllers/exam_guide_controller.dart';

class ExamGuideBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamGuideController>(() => ExamGuideController());
  }
}
