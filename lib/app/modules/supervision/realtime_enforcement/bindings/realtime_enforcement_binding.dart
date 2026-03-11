import 'package:get/get.dart';
import '../../../../services/location_service.dart';
import '../../../../services/permission_service.dart';
import '../controllers/realtime_enforcement_controller.dart';

class RealtimeEnforcementBinding extends Bindings {
  @override
  void dependencies() {
    // 注册服务（如果还没注册）
    if (!Get.isRegistered<PermissionService>()) {
      Get.lazyPut<PermissionService>(() => PermissionService());
    }
    if (!Get.isRegistered<LocationService>()) {
      Get.lazyPut<LocationService>(() => LocationService());
    }
    
    // 注册控制器
    Get.lazyPut<RealtimeEnforcementController>(
      () => RealtimeEnforcementController(),
    );
  }
}
