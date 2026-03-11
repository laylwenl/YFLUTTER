import 'package:get/get.dart';
import '../controllers/exam_paper_controller.dart';

class ExamPaperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExamPaperController>(() => ExamPaperController());
  }
}
