import 'package:get/get.dart';
import '../controllers/exam_test_controller.dart';

class ExamTestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamTestController>(() => ExamTestController());
  }
}
