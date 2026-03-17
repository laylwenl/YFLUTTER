import 'package:get/get.dart';
import '../controllers/trace_query_controller.dart';

class TraceQueryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TraceQueryController>(() => TraceQueryController());
  }
}
