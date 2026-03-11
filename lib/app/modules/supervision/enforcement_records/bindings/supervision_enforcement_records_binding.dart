import 'package:get/get.dart';
import '../controllers/supervision_enforcement_records_controller.dart';

class SupervisionEnforcementRecordsBinding extends Bindings {
  @override
  void dependencies() {
    // 注册控制器
    Get.lazyPut<SupervisionEnforcementRecordsController>(
      () => SupervisionEnforcementRecordsController(),
    );
  }
}
