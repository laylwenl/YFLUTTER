import 'package:get/get.dart';
import 'common_selector_controller.dart';

class CommonSelectorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CommonSelectorController>(() => CommonSelectorController());
  }
}
