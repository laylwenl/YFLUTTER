import 'package:get/get.dart';

import '../controllers/supervision_location_center_controller.dart';

class SupervisionLocationCenterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupervisionLocationCenterController>(
      () => SupervisionLocationCenterController(),
    );
  }
}
