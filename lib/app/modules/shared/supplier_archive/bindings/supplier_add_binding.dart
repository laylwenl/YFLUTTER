import 'package:get/get.dart';
import '../controllers/supplier_add_controller.dart';

class SupplierAddBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupplierAddController>(
      () => SupplierAddController(),
    );
  }
}
