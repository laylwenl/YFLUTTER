import 'package:get/get.dart';
import '../../../../widgets/index.dart';

/// 功能模块项
class ModuleItem {
  final String icon;
  final String label;
  final String? path;
  final String? type;

  ModuleItem({required this.icon, required this.label, this.path, this.type});
}

class SupervisionHomeController extends GetxController with BottomNavMixin {
  // 通知数量
  final notificationCount = 2.obs;

  // 用户角色代码（从用户信息获取）
  final roleCode = 'MARKET_SUPERVISION'.obs;

  // 企业管理模块
  List<ModuleItem> get enterpriseModules {
    final modules = <ModuleItem>[];

    // 根据角色添加企业类型
    if (roleCode.value == 'MARKET_SUPERVISION') {
      modules.addAll([
        ModuleItem(
          icon: 'add',
          label: '生产企业',
          path: '/enterprise/add?type=1',
          type: 'production',
        ),
        ModuleItem(
          icon: 'add',
          label: '流通企业',
          path: '/enterprise/add?type=2',
          type: 'circulation',
        ),
        ModuleItem(
          icon: 'add',
          label: '餐饮企业',
          path: '/enterprise/add?type=3',
          type: 'catering',
        ),
      ]);
    } else if (roleCode.value == 'PRODUCTION_SUPERVISION') {
      modules.add(
        ModuleItem(
          icon: 'add',
          label: '生产企业',
          path: '/enterprise/add?type=1',
          type: 'production',
        ),
      );
    } else if (roleCode.value == 'CIRCULATION_SUPERVISION') {
      modules.add(
        ModuleItem(
          icon: 'add',
          label: '流通企业',
          path: '/enterprise/add?type=2',
          type: 'circulation',
        ),
      );
    } else if (roleCode.value == 'CATERING_SUPERVISION') {
      modules.add(
        ModuleItem(
          icon: 'add',
          label: '餐饮企业',
          path: '/enterprise/add?type=3',
          type: 'catering',
        ),
      );
    }

    // 添加企业档案
    modules.add(
      ModuleItem(
        icon: 'home',
        label: '企业档案',
        path: '/supervision/enterprise-archive',
      ),
    );

    return modules;
  }

  // 执法仪模块
  final lawEnforcementModules = <ModuleItem>[
    ModuleItem(
      icon: 'camera',
      label: '实时执法',
      path: '/supervision/realtime-enforcement',
    ),
    ModuleItem(
      icon: 'file',
      label: '文件管理',
      path: '/supervision/file-management',
    ),
    ModuleItem(
      icon: 'location',
      label: '定位中心',
      path: '/supervision/location-center',
    ),
    ModuleItem(
      icon: 'list',
      label: '执法记录',
      path: '/supervision/enforcement-records',
    ),
  ];

  // 溯源管理模块
  final traceabilityModules = <ModuleItem>[
    ModuleItem(icon: 'search', label: '追溯查询', path: '/trace-query'),
    ModuleItem(
      icon: 'person',
      label: '供应商档案',
      path: '/shared/supplier-archive',
    ),
    ModuleItem(icon: 'food', label: '食品档案', path: '/shared/food-archive'),
  ];

  /// 处理模块点击
  void handleModuleClick(ModuleItem item) {
    if (item.path != null) {
      Get.toNamed(item.path!);
    } else {
      Get.snackbar('提示', '功能开发中');
    }
  }
}
