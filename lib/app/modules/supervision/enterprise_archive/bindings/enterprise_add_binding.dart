import 'package:get/get.dart';
import '../controllers/enterprise_add_controller.dart';

class EnterpriseAddBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EnterpriseAddController>(() => EnterpriseAddController());
  }
}
