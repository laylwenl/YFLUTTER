import 'package:get/get.dart';
import 'paginated_selector_controller.dart';

class PaginatedSelectorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PaginatedSelectorController>(
      () => PaginatedSelectorController(),
    );
  }
}
