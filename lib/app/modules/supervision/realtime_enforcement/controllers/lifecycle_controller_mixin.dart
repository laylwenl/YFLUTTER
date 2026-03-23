import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// 生命周期管理 Mixin
/// 负责：应用前后台切换处理、相机恢复逻辑、推流恢复逻辑、防抖处理
mixin LifecycleControllerMixin on GetxController {
  // 需要子类提供的方法
  Future<bool> reinitializeCamera();
  Future<bool> resumeStreaming(String savedPushUrl);
  Future<bool> resumeIntercom();
  RxBool get isPushing;
  RxString get pushUrl;
  RxBool get isDispatched;
  RxBool get isTalking;

  // 生命周期状态
  bool _isResuming = false;
  Timer? _resumeDebounceTimer;
  bool _isFirstLaunch = true; // 标记是否首次启动
  bool _isRequestingPermissions = false; // 标记是否正在请求权限

  // 恢复状态（用于界面显示）
  final isRecovering = false.obs;

  /// 设置权限请求标志
  void setRequestingPermissions(bool value) {
    _isRequestingPermissions = value;
  }

  /// 处理应用生命周期变化
  void handleAppLifecycleStateChanged(AppLifecycleState state) {
    print('[LifecycleMixin] ========== 应用生命周期变化: $state ==========');

    switch (state) {
      case AppLifecycleState.resumed:
        // 应用恢复到前台 - 使用防抖避免重复触发
        _scheduleAppResumed();
        break;
      case AppLifecycleState.paused:
        // 应用进入后台
        _cancelResumeDebounce();
        _handleAppPaused();
        break;
      case AppLifecycleState.inactive:
        // 应用处于非活动状态（如来电、权限对话框）
        // 不做处理，避免干扰
        print('[LifecycleMixin] 应用处于非活动状态（忽略）');
        break;
      case AppLifecycleState.detached:
        // 应用即将终止
        print('[LifecycleMixin] 应用即将终止');
        break;
      case AppLifecycleState.hidden:
        // 应用被隐藏
        print('[LifecycleMixin] 应用被隐藏');
        break;
    }
  }

  /// 取消恢复防抖定时器
  void _cancelResumeDebounce() {
    _resumeDebounceTimer?.cancel();
    _resumeDebounceTimer = null;
  }

  /// 计划应用恢复处理（防抖）
  void _scheduleAppResumed() {
    // 如果是首次启动，忽略 resumed 事件
    if (_isFirstLaunch) {
      print('[LifecycleMixin] 首次启动，忽略 resumed 事件');
      _isFirstLaunch = false;
      return;
    }

    // 取消之前的定时器
    _cancelResumeDebounce();

    // 如果正在恢复中，忽略
    if (_isResuming) {
      print('[LifecycleMixin] 正在恢复中，忽略重复触发');
      return;
    }

    // 延迟 500ms 执行，避免 inactive 状态干扰
    _resumeDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (!_isResuming) {
        _handleAppResumed();
      }
    });
  }

  /// 处理应用恢复到前台
  Future<void> _handleAppResumed() async {
    // 如果正在请求权限,忽略恢复事件
    if (_isRequestingPermissions) {
      print('[LifecycleMixin] 正在请求权限,忽略恢复事件');
      return;
    }

    // 设置恢复标志，防止重复执行
    if (_isResuming) {
      print('[LifecycleMixin] 已在恢复中，跳过');
      return;
    }

    _isResuming = true;
    isRecovering.value = true; // 设置恢复状态，界面显示"正在恢复相机..."

    try {
      print('[LifecycleMixin] 应用恢复到前台，检查相机和推流状态...');

      // 记录推流状态
      final wasPushing = isPushing.value;
      final savedPushUrl = pushUrl.value;

      // 如果正在推流，先停止推流
      if (wasPushing) {
        print('[LifecycleMixin] 先停止推流以释放相机资源...');
        // 注意：这里需要调用子类的停止推流方法
        // 暂时只重置状态，实际停止由子类处理
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // 强制重新初始化相机
      final cameraInitialized = await reinitializeCamera();

      if (!cameraInitialized) {
        isRecovering.value = false; // 恢复失败，清除恢复状态
        return;
      }

      // 如果之前在推流，重新开始推流
      if (wasPushing && savedPushUrl.isNotEmpty) {
        final pushSuccess = await resumeStreaming(savedPushUrl);
        if (!pushSuccess) {
          // 推流恢复失败已在 resumeStreaming 中处理
        }
      } else {
        print('[LifecycleMixin] 之前未在推流，无需恢复');
      }

      // 恢复对讲（如果之前在对讲）
      await resumeIntercom();
    } catch (e) {
      print('[LifecycleMixin] ❌ 应用恢复处理异常: $e');
      Get.snackbar('错误', '恢复失败: $e');
    } finally {
      // 清除恢复标志和恢复状态
      _isResuming = false;
      isRecovering.value = false; // 恢复完成，清除恢复状态
    }
  }

  /// 处理应用进入后台
  void _handleAppPaused() {
    print('[LifecycleMixin] 应用进入后台');
    // 标记不再是首次启动
    _isFirstLaunch = false;
    // 不停止推流，保持推流状态
    // 只记录当前状态，以便恢复时使用
    print('[LifecycleMixin] 当前推流状态: ${isPushing.value}');
    print('[LifecycleMixin] 当前对讲状态: ${isTalking.value}');
  }

  /// 清理生命周期资源
  void disposeLifecycle() {
    print('[LifecycleMixin] 清理生命周期资源...');
    _cancelResumeDebounce();
  }
}
