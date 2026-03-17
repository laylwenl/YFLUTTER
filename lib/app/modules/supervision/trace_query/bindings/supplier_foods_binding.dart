import 'package:get/get.dart';
import '../controllers/supplier_foods_controller.dart';

class SupplierFoodsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupplierFoodsController>(() => SupplierFoodsController());
  }
}
