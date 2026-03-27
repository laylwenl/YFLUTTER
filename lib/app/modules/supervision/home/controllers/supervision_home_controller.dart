import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../../../../controllers/auth_controller.dart';

/// 功能模块项
class ModuleItem {
  final String icon;
  final String label;
  final String? path;
  final String? type;

  ModuleItem({required this.icon, required this.label, this.path, this.type});
}

class SupervisionHomeController extends GetxController with BottomNavMixin {
  final AuthController _authController = Get.find<AuthController>();

  // 通知数量
  final notificationCount = 2.obs;

  // 获取用户角色代码
  String? get roleCode => _authController.userRoleCode;

  // 企业管理模块
  List<ModuleItem> get enterpriseModules {
    final modules = <ModuleItem>[];
    final role = roleCode;

    print('监管侧首页 - 用户角色代码: $role');

    // 根据角色添加企业类型
    if (role == 'MARKET_SUPERVISION' || role == 'SUPER_ADMIN') {
      // 市场监管和超级管理员：显示所有三个
      print('显示所有三个企业类型入口');
      modules.addAll([
        ModuleItem(
          icon: 'add',
          label: '生产企业',
          path: '/supervision/enterprise-add?type=1',
          type: 'production',
        ),
        ModuleItem(
          icon: 'add',
          label: '流通企业',
          path: '/supervision/enterprise-add?type=2',
          type: 'circulation',
        ),
        ModuleItem(
          icon: 'add',
          label: '餐饮企业',
          path: '/supervision/enterprise-add?type=3',
          type: 'catering',
        ),
      ]);
    } else if (role == 'PRODUCTION_SUPERVISION') {
      // 生产监管：只显示生产企业
      print('只显示生产企业入口');
      modules.add(
        ModuleItem(
          icon: 'add',
          label: '生产企业',
          path: '/supervision/enterprise-add?type=1',
          type: 'production',
        ),
      );
    } else if (role == 'CIRCULATION_SUPERVISION') {
      // 流通监管：只显示流通企业
      print('只显示流通企业入口');
      modules.add(
        ModuleItem(
          icon: 'add',
          label: '流通企业',
          path: '/supervision/enterprise-add?type=2',
          type: 'circulation',
        ),
      );
    } else if (role == 'CATERING_SUPERVISION') {
      // 餐饮监管：只显示餐饮企业
      print('只显示餐饮企业入口');
      modules.add(
        ModuleItem(
          icon: 'add',
          label: '餐饮企业',
          path: '/supervision/enterprise-add?type=3',
          type: 'catering',
        ),
      );
    }

    // 添加企业档案（根据角色添加对应的企业类型参数）
    String? archivePath = '/supervision/enterprise-archive';
    if (role == 'PRODUCTION_SUPERVISION') {
      archivePath = '/supervision/enterprise-archive?type=1';
    } else if (role == 'CIRCULATION_SUPERVISION') {
      archivePath = '/supervision/enterprise-archive?type=2';
    } else if (role == 'CATERING_SUPERVISION') {
      archivePath = '/supervision/enterprise-archive?type=3';
    }

    modules.add(ModuleItem(icon: 'home', label: '企业档案', path: archivePath));

    // 添加企业认领
    modules.add(
      ModuleItem(
        icon: 'person',
        label: '企业认领',
        path: '/supervision/enterprise-claim',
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
    ModuleItem(icon: 'search', label: '追溯查询', path: '/supervision/trace-query'),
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
      final uri = Uri.parse(item.path!);
      final path = uri.path;
      final params = uri.queryParameters;

      if (params.isNotEmpty) {
        Get.toNamed(path, arguments: params);
      } else {
        Get.toNamed(path);
      }
    } else {
      Get.snackbar('提示', '功能开发中');
    }
  }
}
