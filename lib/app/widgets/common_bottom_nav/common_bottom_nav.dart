import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';

/// 通用底部导航栏组件
class CommonBottomNav extends StatelessWidget {
  const CommonBottomNav({required this.currentIndex, required this.onTap, this.items, super.key});

  final int currentIndex;
  final Function(int) onTap;
  final List<BottomNavigationBarItem>? items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF3B82F6),
        unselectedItemColor: Colors.grey,
        elevation: 0, // 移除默认阴影，使用自定义阴影
        backgroundColor: Colors.transparent, // 背景透明，使用 Container 的背景色
        items:
            items ??
            const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: '首页',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: '我的',
              ),
            ],
      ),
    );
  }
}

/// 底部导航栏控制器 Mixin
/// 为需要底部导航的页面提供统一的导航逻辑
mixin BottomNavMixin on GetxController {
  // 当前选中的底部导航索引
  final currentTabIndex = 0.obs;

  /// 切换底部导航
  void changeTab(int index) {
    if (currentTabIndex.value == index) {
      // 如果点击的是当前页面，不做任何操作
      return;
    }

    currentTabIndex.value = index;

    // 根据索引跳转到对应页面
    switch (index) {
      case 0:
        // 返回首页 - 需要根据用户角色判断
        final authController = Get.find<AuthController>();
        final homeRoute = authController.homeRoute;
        Get.offAllNamed(homeRoute);
        break;
      case 1:
        // 跳转到我的页面
        Get.toNamed('/me');
        break;
    }
  }

  /// 重置导航索引（从我的页面返回首页时调用）
  void resetTabIndex() {
    currentTabIndex.value = 0;
  }
}
