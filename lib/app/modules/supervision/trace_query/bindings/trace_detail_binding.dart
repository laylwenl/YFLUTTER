import 'package:get/get.dart';
import '../controllers/trace_detail_controller.dart';

class TraceDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<TraceDetailController>(TraceDetailController());
  }
}
