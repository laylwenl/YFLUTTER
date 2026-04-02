import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:y_flutter/app/modules/home/views/home_view.dart';
import 'package:y_flutter/app/modules/home/views/component_detail_view.dart';
import 'package:y_flutter/app/modules/auth/views/login_view.dart';
import 'package:y_flutter/app/core/services/storage_service.dart';

/// 路由管理逻辑，基于 go_router 实现
abstract class AppRouter {
  /// 全局路由配置
  static final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeView(),
      ),
      GoRoute(
        path: '/component-detail/:name',
        builder: (context, state) {
          final name = state.pathParameters['name'] ?? '';
          return ComponentDetailView(componentName: name);
        },
      ),
    ],
    
    /// 路由生命周期拦截器（守卫）
    redirect: (context, state) {
      // 检查登录状态
      // TODO: 结合 Riverpod 的 AuthStateProvider 实现更灵活的权限控制
      final storage = StorageService.instance;
      final isLoggedIn = storage.getAccessToken() != null;
      
      final isLoggingIn = state.matchedLocation == '/login';
      
      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }
      
      if (isLoggedIn && isLoggingIn) {
        return '/home';
      }
      
      return null;
    },
  );
}
