import 'package:get/get.dart';

import '../controllers/supervision_file_management_controller.dart';

class SupervisionFileManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupervisionFileManagementController>(
      () => SupervisionFileManagementController(),
    );
  }
}
