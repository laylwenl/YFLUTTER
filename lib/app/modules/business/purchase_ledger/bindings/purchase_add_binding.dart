import 'package:get/get.dart';
import '../controllers/purchase_add_controller.dart';

class PurchaseAddBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PurchaseAddController>(
      () => PurchaseAddController(),
    );
  }
}
