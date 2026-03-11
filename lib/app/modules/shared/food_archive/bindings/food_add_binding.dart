import 'package:get/get.dart';
import '../controllers/food_add_controller.dart';

class FoodAddBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FoodAddController>(() => FoodAddController());
  }
}
