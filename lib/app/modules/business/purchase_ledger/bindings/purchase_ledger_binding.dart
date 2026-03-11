import 'package:get/get.dart';
import '../controllers/purchase_ledger_controller.dart';

class PurchaseLedgerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PurchaseLedgerController>(
      () => PurchaseLedgerController(),
    );
  }
}
