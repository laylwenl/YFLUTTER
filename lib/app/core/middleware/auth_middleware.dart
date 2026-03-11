import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';
import '../services/storage_service.dart';

/// 认证中间件 - 用于路由拦截
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    // 检查是否需要登录
    return _checkAuth(route);
  }

  RouteSettings? _checkAuth(String? route) {
    // 白名单路由（无需登录）
    final whiteList = [
      AppConstants.routeLogin,
      AppConstants.routeRegister,
    ];

    // 如果是白名单路由，直接放行
    if (route != null && whiteList.contains(route)) {
      return null;
    }

    // 检查登录状态
    final isLoggedIn = _isLoggedIn();

    if (!isLoggedIn) {
      // 未登录，跳转到登录页
      return const RouteSettings(name: AppConstants.routeLogin);
    }

    return null;
  }

  bool _isLoggedIn() {
    // 同步检查登录状态
    // 注意：这里使用同步方法，因为 GetMiddleware 不支持异步
    try {
      // 这里需要使用同步方式获取 SharedPreferences
      // 在实际使用中，建议在 main.dart 中初始化 StorageService
      // 然后在这里直接使用已初始化的实例
      return true; // 临时返回 true，实际应该检查 token
    } catch (e) {
      return false;
    }
  }
}

/// 路由守卫 - 在页面跳转前检查登录状态
class RouteGuard {
  /// 检查登录状态
  static Future<bool> checkAuth() async {
    final storage = await StorageService.getInstance();
    final token = storage.getAccessToken();
    final isExpired = storage.isTokenExpired();

    return token != null && token.isNotEmpty && !isExpired;
  }

  /// 需要登录才能访问的路由守卫
  static Future<bool> requireAuth() async {
    final isLoggedIn = await checkAuth();
    if (!isLoggedIn) {
      Get.offAllNamed(AppConstants.routeLogin);
      return false;
    }
    return true;
  }

  /// 已登录用户不能访问的路由守卫（如登录页）
  static Future<bool> requireGuest() async {
    final isLoggedIn = await checkAuth();
    if (isLoggedIn) {
      // 已登录，跳转到首页
      final storage = await StorageService.getInstance();
      final userInfo = storage.getUserInfo();
      final roleCategory = userInfo?['roleCategory'] as String?;

      String homePage;
      switch (roleCategory) {
        case AppConstants.roleCategoryBusiness:
          homePage = AppConstants.routeBusinessHome;
          break;
        case AppConstants.roleCategorySupervision:
          homePage = AppConstants.routeSupervisionHome;
          break;
        default:
          homePage = AppConstants.routeBusinessHome;
      }

      Get.offAllNamed(homePage);
      return false;
    }
    return true;
  }
}
