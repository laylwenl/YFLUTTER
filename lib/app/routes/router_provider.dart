import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../modules/home/views/home_view.dart';
import '../modules/home/views/component_detail_view.dart';
import '../modules/auth/views/login_view.dart';
import '../providers/auth_provider.dart';

part 'router_provider.g.dart';

@riverpod
GoRouter router(RouterRef ref) {
  final authState = ref.watch(authStateProvider);
  final isLoggedIn = authState.valueOrNull ?? false;

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _RouterListenable(ref, authStateProvider), 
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
    
    redirect: (context, state) {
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

/// 辅助类：将 Riverpod 的状态转换为 GoRouter 可用的 Listenable
class _RouterListenable extends ChangeNotifier {
  _RouterListenable(Ref ref, ProviderBase<Object?> provider) {
    ref.listen(provider, (_, __) => notifyListeners());
  }
}
