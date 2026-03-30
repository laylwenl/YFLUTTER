import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../../../../routes/app_pages.dart';
import '../../../../controllers/app_controller.dart';
import '../../../../core/utils/toast_util.dart';

/// 功能模块项
class ModuleItem {

  ModuleItem({
    required this.iconClass,
    required this.label,
    required this.description,
    required this.iconColor,
    this.path,
  });
  final String iconClass;
  final String label;
  final String description;
  final String iconColor;
  final String? path;
}

class BusinessHomeController extends GetxController with BottomNavMixin {
  final AppController _appController = Get.find<AppController>();

  // 通知数量（后续可从接口获取）
  final notificationCount = 2.obs;

  // 档案管理模块
  final archiveModules = <ModuleItem>[
    ModuleItem(
      iconClass: 'purchase',
      label: '进货台账',
      description: '修改/删除进货记录',
      iconColor: '#14b8a6',
      path: Routes.PURCHASE_LEDGER,
    ),
    ModuleItem(
      iconClass: 'supplier',
      label: '供应商',
      description: '修改/删除供应商信息',
      iconColor: '#8b5cf6',
      path: Routes.SUPPLIER_ARCHIVE,
    ),
    ModuleItem(
      iconClass: 'food',
      label: '食品档案',
      description: '修改/删除食品信息',
      iconColor: '#f97316',
      path: Routes.FOOD_ARCHIVE,
    ),
  ];

  // 培训考试模块
  final trainingModules = <ModuleItem>[
    ModuleItem(
      iconClass: 'training',
      label: '培训考试',
      description: '从业人员在线培训考试',
      iconColor: '#3b82f6',
      path: Routes.EXAM_HOME,
    ),
  ];

  /// 处理模块点击
  void handleModuleClick(ModuleItem item) {
    if (item.path != null) {
      // 如果是培训考试模块，检查是否需要显示引导页
      if (item.path == Routes.EXAM_HOME) {
        if (_appController.examGuideVisited.value) {
          // 已访问过引导页，直接进入考试首页
          Get.toNamed(Routes.EXAM_HOME);
        } else {
          // 未访问过引导页，先进入引导页
          Get.toNamed(Routes.EXAM_GUIDE);
        }
        // 临时测试 - 强制显示引导页
        // Get.toNamed(Routes.EXAM_GUIDE);
      } else {
        Get.toNamed(item.path!);
      }
    } else {
      ToastUtil.info('功能开发中');
    }
  }
}
