import 'package:get/get.dart';
import 'tree_selector_controller.dart';

class TreeSelectorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TreeSelectorController>(() => TreeSelectorController());
  }
}
