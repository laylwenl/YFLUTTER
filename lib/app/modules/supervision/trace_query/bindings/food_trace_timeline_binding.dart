import 'package:get/get.dart';
import '../controllers/food_trace_timeline_controller.dart';

class FoodTraceTimelineBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FoodTraceTimelineController>(
      () => FoodTraceTimelineController(),
    );
  }
}
