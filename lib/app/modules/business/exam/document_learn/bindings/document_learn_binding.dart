import 'package:get/get.dart';
import '../controllers/document_learn_controller.dart';

class DocumentLearnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DocumentLearnController>(() => DocumentLearnController());
  }
}
