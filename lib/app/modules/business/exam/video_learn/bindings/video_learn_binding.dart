import 'package:get/get.dart';
import '../controllers/video_learn_controller.dart';

class VideoLearnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VideoLearnController>(() => VideoLearnController());
  }
}
