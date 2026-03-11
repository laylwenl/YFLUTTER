import 'package:get/get.dart';
import '../controllers/enterprise_archive_controller.dart';

class EnterpriseArchiveBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EnterpriseArchiveController>(
      () => EnterpriseArchiveController(),
    );
  }
}
