import 'package:get/get.dart';
import '../controllers/food_archive_controller.dart';

class FoodArchiveBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FoodArchiveController>(
      () => FoodArchiveController(),
    );
  }
}
