import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/services/storage_service.dart';

part 'auth_provider.g.dart';

/// 认证状态管理 (迁移至 AsyncValue 以支持加载中状态)
@riverpod
class AuthState extends _$AuthState {
  @override
  FutureOr<bool> build() {
    // 初始从本地存储读取
    final storage = StorageService.instance;
    return storage.getAccessToken() != null;
  }

  /// 登录
  Future<bool> login({required String username, required String password}) async {
    state = const AsyncValue.loading();
    // TODO: 调用真正的 AuthRepository
    await Future.delayed(const Duration(seconds: 1));
    
    // 模拟成功
    StorageService.instance.setAccessToken('mock_token');
    state = const AsyncValue.data(true);
    return true;
  }

  /// 退出
  void logout() {
    StorageService.instance.clearAuthData();
    state = const AsyncValue.data(false);
  }
}
