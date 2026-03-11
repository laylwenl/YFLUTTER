import 'package:get/get.dart';
import '../controllers/supervision_home_controller.dart';

class SupervisionHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupervisionHomeController>(
      () => SupervisionHomeController(),
    );
  }
}
