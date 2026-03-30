import 'dart:async';
import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/app_logger.dart';

/// 考试页面生命周期 Mixin
/// 封装考试过程中的异常退出处理：
/// - 返回按钮（手机返回键/导航栏返回）
/// - 应用进入后台（AppLifecycleState）
/// - 断网/恢复网络
///
/// 使用方式：
/// 1. Controller with WidgetsBindingObserver
/// 2. with ExamLifecycleMixin
/// 3. 在 onInit 中调用 initExamLifecycle()
/// 4. 在 onClose 中调用 disposeExamLifecycle()
/// 5. 实现抽象成员
mixin ExamLifecycleMixin on GetxController, WidgetsBindingObserver {
  /// 当前考试ID（子类必须实现）
  int get examId;

  /// 当前试卷ID（子类必须实现）
  int get paperId;

  /// 是否已提交（子类必须实现）
  bool get hasSubmitted;

  /// 剩余时间（秒）
  int get remainingSeconds;

  /// 异常行为记录列表（子类必须实现）
  List<Map<String, dynamic>> get abnormalBehaviors;

  /// 添加异常行为记录（子类必须实现）
  void recordAbnormalBehavior(String type, String description);

  /// 执行提交试卷（子类必须实现）
  Future<void> submitPaper();

  /// 显示提示消息（子类必须实现）
  void showMessage(String title, String message, {bool isError = false});

  /// 获取未答题数量（子类必须实现）
  int get unansweredCount;

  // ==================== Mixin 内部实现 ====================

  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isConnected = true;
  DateTime? _disconnectTime;
  Timer? _autoSubmitTimer;
  DateTime? _backgroundTime;
  bool _isInBackground = false;
  bool _autoSubmitCompleted = false;

  /// 初始化生命周期监听（在 onInit 中调用）
  void initExamLifecycle() {
    WidgetsBinding.instance.addObserver(this);
    _initConnectivityListener();
    // 延迟检查待提交，等试卷数据加载完成后再处理（数据加载约需2-3秒）
    Future.delayed(const Duration(seconds: 4), () {
      checkPendingSubmit();
    });
  }

  /// 移除生命周期监听（在 onClose 中调用）
  void disposeExamLifecycle() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription?.cancel();
    _autoSubmitTimer?.cancel();
  }

  /// 检查并处理待提交的考试（进入页面时调用）
  Future<void> checkPendingSubmit() async {
    final prefs = await SharedPreferences.getInstance();
    final pendingExamId = prefs.getInt('pending_exam_id');
    final pendingPaperId = prefs.getInt('pending_paper_id');

    if (pendingExamId != null && pendingPaperId != null && pendingExamId > 0) {
      final backgroundTimeStr = prefs.getString('pending_background_time');
      if (backgroundTimeStr != null) {
        final bgTime = DateTime.parse(backgroundTimeStr);
        final duration = DateTime.now().difference(bgTime).inSeconds;

        // 检查试卷数据是否已加载完成
        if (examId > 0 && paperId > 0 && duration >= 3) {
          try {
            await submitPaper();
            // 提交成功后清除本地存储
            await prefs.remove('pending_exam_id');
            await prefs.remove('pending_paper_id');
            await prefs.remove('pending_background_time');
          } catch (e, stackTrace) {
            // 提交失败，保留本地存储，下次进入时再尝试
            // 错误消息已在 submitPaper 中显示
          }
        } else if (examId > 0 && paperId > 0 && duration < 3) {
          // 3秒内返回，不需要提交，清除待提交状态
          await prefs.remove('pending_exam_id');
          await prefs.remove('pending_paper_id');
          await prefs.remove('pending_background_time');
        } else {
          // 数据还没加载完成，保留本地存储，等下次进入时再处理
        }
      }
    }
  }

  /// 初始化网络监听
  void _initConnectivityListener() {
    Future.delayed(const Duration(milliseconds: 500), () {
      _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
        ConnectivityResult result,
      ) {
        // 新版本返回单个 ConnectivityResult，转为 List 处理
        _handleConnectivityChange([result]);
      });
    });
  }

  /// 处理网络状态变化
  void _handleConnectivityChange(List<ConnectivityResult> results) {
    if (hasSubmitted) return;

    final result = results.isNotEmpty ? results.first : ConnectivityResult.none;
    final hasConnection = result != ConnectivityResult.none;

    if (!hasConnection && _isConnected) {
      // 断网
      _isConnected = false;
      _disconnectTime = DateTime.now();
      recordAbnormalBehavior('disconnect', '网络断开');
      _onNetworkDisconnected();
    } else if (hasConnection && !_isConnected) {
      // 网络恢复
      final duration = _disconnectTime != null
          ? DateTime.now().difference(_disconnectTime!).inSeconds
          : 0;
      _isConnected = true;
      recordAbnormalBehavior('reconnect', '网络恢复，断网时长: ${duration}秒');
      _disconnectTime = null;
      _onNetworkReconnected();
    }
  }

  /// 断网时的处理
  void _onNetworkDisconnected() {
    showMessage('网络异常', '检测到网络断开，答案已自动保存到本地。请尽快恢复网络连接。');
  }

  /// 网络恢复时的处理
  void _onNetworkReconnected() {
    showMessage('网络已恢复', '网络连接已恢复，可以继续答题', isError: false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (hasSubmitted) return;

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        _handleAppToBackground();
        break;
      case AppLifecycleState.resumed:
        _handleAppToForeground();
        break;
      default:
        break;
    }
  }

  /// 处理应用进入后台
  void _handleAppToBackground() {
    if (_isInBackground) return;
    _isInBackground = true;
    _backgroundTime = DateTime.now();
    recordAbnormalBehavior('background', '应用进入后台');

    _savePendingSubmit();
    showMessage('提示', '检测到应用进入后台，3秒后将自动提交试卷');
    _scheduleAutoSubmit();
  }

  /// 处理应用恢复到前台
  void _handleAppToForeground() {
    if (!_isInBackground) return;

    final duration = _backgroundTime != null
        ? DateTime.now().difference(_backgroundTime!).inSeconds
        : 0;

    _autoSubmitTimer?.cancel();
    _autoSubmitTimer = null;

    // 统一由定时器处理自动提交，避免重复提交
    if (_autoSubmitCompleted) {
      showMessage('提示', '检测到应用在后台超过3秒，试卷已自动提交');
      _clearPendingSubmit();
    } else if (duration < 3) {
      // 3秒内返回，取消定时器，清除待提交状态，继续答题
      showMessage('提示', '已返回考试页面，继续答题');
      _clearPendingSubmit();
    } else {
      // 超过3秒但定时器没触发（可能因为已经在提交中），这里不再重复提交
      // 交给定时器或者手动提交处理
      showMessage('提示', '已返回考试页面');
    }

    _isInBackground = false;
    _backgroundTime = null;
  }

  /// 延迟自动提交
  void _scheduleAutoSubmit() {
    _autoSubmitTimer?.cancel();
    _autoSubmitTimer = Timer(const Duration(seconds: 3), () {
      _doAutoSubmit();
    });
  }

  /// 执行自动提交
  void _doAutoSubmit() {
    if (hasSubmitted) return;
    _autoSubmitCompleted = true;
    _performAutoSubmitInternal('后台超时');
  }

  /// 统一的自动提交方法（进入后台、断网、关机等都使用这个方法）
  ///
  /// 参数 [reason] 表示触发自动提交的原因，用于日志和异常行为记录
  ///
  /// 这是一个受保护的方法，子类可以调用
  Future<void> performAutoSubmit(String reason) async {
    await _performAutoSubmitInternal(reason);
  }

  /// 内部实现的自动提交方法
  Future<void> _performAutoSubmitInternal(String reason) async {
    if (hasSubmitted) return;

    try {
      recordAbnormalBehavior('auto_submit', '自动提交: $reason');
      await submitPaper();
    } catch (e, stackTrace) {
      // 提交失败时保存待提交状态，下次进入时重试
      await _savePendingSubmit();
      AppLogger.e('自动提交失败 ($reason): $e', error: e, stackTrace: stackTrace);
    }
  }

  /// 保存待提交信息到本地
  Future<void> _savePendingSubmit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('pending_exam_id', examId);
      await prefs.setInt('pending_paper_id', paperId);
      await prefs.setString(
        'pending_background_time',
        DateTime.now().toIso8601String(),
      );
    } catch (_) {}
  }

  /// 清除待提交状态
  Future<void> _clearPendingSubmit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('pending_exam_id');
      await prefs.remove('pending_paper_id');
      await prefs.remove('pending_background_time');
    } catch (_) {}
  }

  /// 处理返回按钮（子类在 handleBack 中调用此方法）
  Future<bool> handleBackPress() async {
    if (hasSubmitted) return true;

    final un = unansweredCount;
    final content = un > 0
        ? '您还有 $un 题未作答，返回后将自动提交答卷。\n\n确认要返回并提交吗？'
        : '返回后将自动提交答卷，确认要返回吗？';

    // 使用 BrnDialogManager 显示确认弹窗，与交卷弹窗保持一致
    final dialogContext = Get.context!;

    // 使用 Completer 来处理异步回调
    final completer = Completer<bool>();

    BrnDialogManager.showConfirmDialog(
      dialogContext,
      title: '温馨提示',
      message: content,
      cancel: '继续答题',
      confirm: '确认返回',
      onConfirm: () {
        Navigator.of(dialogContext, rootNavigator: true).pop();
        completer.complete(true);
      },
      onCancel: () {
        Navigator.of(dialogContext, rootNavigator: true).pop();
        completer.complete(false);
      },
    );

    // 等待用户选择
    final result = await completer.future;

    if (result) {
      await performAutoSubmit('用户返回');
      return true;
    }
    return false;
  }
}
