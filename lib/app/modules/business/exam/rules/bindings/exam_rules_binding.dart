import 'package:get/get.dart';
import '../controllers/exam_rules_controller.dart';

class ExamRulesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamRulesController>(() => ExamRulesController());
  }
}
