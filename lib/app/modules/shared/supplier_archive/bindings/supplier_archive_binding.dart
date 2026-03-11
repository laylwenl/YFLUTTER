import 'package:get/get.dart';
import '../controllers/supplier_archive_controller.dart';

class SupplierArchiveBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupplierArchiveController>(
      () => SupplierArchiveController(),
    );
  }
}
