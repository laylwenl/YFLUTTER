import 'package:get/get.dart';
import '../controllers/enterprise_claim_controller.dart';

class EnterpriseClaimBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EnterpriseClaimController>(() => EnterpriseClaimController());
  }
}
