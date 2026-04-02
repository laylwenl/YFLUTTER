import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/models/auth_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import 'auth_repository_provider.dart';

part 'auth_provider.g.dart';

/// 认证状态模型
class AuthState {
  AuthState({
    this.isLoggedIn = false,
    this.isLoading = false,
    this.currentUser,
  });
  final bool isLoggedIn;
  final bool isLoading;
  final UserModel? currentUser;

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isLoading,
    UserModel? currentUser,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      isLoading: isLoading ?? this.isLoading,
      currentUser: currentUser ?? this.currentUser,
    );
  }
}

/// 认证状态通知器（对应原 AuthController）
@riverpod
class AuthNotifier extends _$AuthNotifier {
  late AuthRepository _repository;

  @override
  FutureOr<AuthState> build() async {
    _repository = ref.watch(authRepositoryProvider);

    // 初始检查登录状态
    final loggedIn = await _repository.isLoggedIn();
    if (loggedIn) {
      final user = await _repository.getLocalUserInfo();
      return AuthState(
        isLoggedIn: true,
        currentUser: user,
      );
    }

    return AuthState();
  }

  /// 登录（Mock - 任何账号密码都能登录）
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    state = AsyncData(state.value!.copyWith(isLoading: true));
    try {
      final loginForm = LoginForm(username: username, password: password);
      await _repository.login(loginForm);

      final user = await _repository.getUserInfo();

      state = AsyncData(state.value!.copyWith(
        isLoading: false,
        isLoggedIn: true,
        currentUser: user,
      ));

      EasyLoading.showSuccess('登录成功');
      return true;
    } catch (e) {
      EasyLoading.showError('登录失败: ${e.toString()}');
      state = AsyncData(state.value!.copyWith(isLoading: false));
      return false;
    }
  }

  /// 退出登录
  Future<void> logout() async {
    state = AsyncData(state.value!.copyWith(isLoading: true));
    try {
      await _repository.logout();
      state = AsyncData(AuthState());
      EasyLoading.showSuccess('已退出登录');
      // 注意：路由跳转由 GoRouter 的 redirect 自动处理或在 View 层手动调用 context.go
    } catch (e) {
      EasyLoading.showError('退出登录失败');
      state = AsyncData(state.value!.copyWith(isLoading: false));
    }
  }
}
