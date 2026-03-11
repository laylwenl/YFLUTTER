import 'package:get/get.dart';
import '../controllers/enterprise_detail_controller.dart';

class EnterpriseDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EnterpriseDetailController>(() => EnterpriseDetailController());
  }
}
