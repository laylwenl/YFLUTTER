import 'dart:async';
import 'package:get/get.dart';
import '../../../../services/rtmp_streaming_service.dart';
import '../../../../services/websocket_service.dart';
import '../../../../core/utils/toast_util.dart';

/// 推流管理 Mixin
/// 负责：RTMP推流启动/停止、推流状态监控、推流统计上报
mixin StreamingControllerMixin on GetxController {
  // 需要子类提供的服务
  RtmpStreamingService get rtmpStreamingService;
  WebSocketService get webSocketService;
  RxBool get isConnected;

  // 推流状态
  final isPushing = false.obs;
  final pushUrl = ''.obs;
  final isDispatched = false.obs;

  // 防抖标志
  bool _isHandlingStartPush = false;
  bool _isHandlingStopPush = false;

  // 推流状态监控定时器
  Timer? _pushStatusTimer;

  /// 处理推流启动指令
  Future<void> handleStartPush(Map<String, dynamic> message) async {
    // 防抖：如果正在处理推流，忽略重复调用
    if (_isHandlingStartPush) {
      print('[StreamingMixin] 正在处理推流启动，忽略重复调用');
      return;
    }

    _isHandlingStartPush = true;

    try {
      print('[StreamingMixin] ========== 收到推流指令 ==========');
      print('[StreamingMixin] 消息内容: $message');

      final data = message['data'] as Map<String, dynamic>?;
      if (data == null) {
        print('[StreamingMixin] ❌ 推流指令数据为空');
        Get.snackbar('错误', '推流指令格式错误');
        webSocketService.sendPushStatus('error', errMsg: '推流指令数据为空');
        return;
      }

      // 获取推流地址
      final urls = data['urls'] as Map<String, dynamic>?;
      if (urls == null) {
        print('[StreamingMixin] ❌ 推流地址为空');
        Get.snackbar('错误', '没有可用的推流地址');
        webSocketService.sendPushStatus('error', errMsg: '推流地址为空');
        return;
      }

      // 优先使用RTMP地址（与Uniapp保持一致）
      final rtmpUrl = urls['rtmp'] as String?;
      final webrtcUrl = urls['webrtc'] as String?;

      String? selectedUrl;
      String protocol = '';

      if (rtmpUrl != null && rtmpUrl.isNotEmpty) {
        selectedUrl = rtmpUrl;
        protocol = 'RTMP';
      } else if (webrtcUrl != null && webrtcUrl.isNotEmpty) {
        selectedUrl = webrtcUrl;
        protocol = 'WebRTC';
      }

      if (selectedUrl == null || selectedUrl.isEmpty) {
        print('[StreamingMixin] ❌ 没有可用的推流地址');
        Get.snackbar('错误', '没有可用的推流地址');
        webSocketService.sendPushStatus('error', errMsg: '没有可用的推流地址');
        return;
      }

      print('[StreamingMixin] 选择推流协议: $protocol');
      print('[StreamingMixin] 推流地址: $selectedUrl');
      print('[StreamingMixin] 媒体服务器IP: ${data['mediaServerIp']}');
      print('[StreamingMixin] 媒体服务器端口: ${data['mediaServerPort']}');
      print('[StreamingMixin] 流ID: ${data['streamId']}');

      pushUrl.value = selectedUrl;
      isDispatched.value = true;

      if (protocol == 'RTMP') {
        // 使用RTMP推流
        print('[StreamingMixin] 准备RTMP推流...');

        // 不要重新初始化！直接使用已有的相机控制器
        if (rtmpStreamingService.controller == null) {
          print('[StreamingMixin] ❌ RTMP服务未初始化，无法推流');
          Get.snackbar('错误', '相机未初始化，请重新进入页面');
          webSocketService.sendPushStatus('error', errMsg: '相机未初始化');
          return;
        }

        print('[StreamingMixin] ✅ RTMP服务已就绪，开始推流');

        // 开始RTMP推流
        print('[StreamingMixin] 开始RTMP推流...');
        final success = await rtmpStreamingService.startStreaming(
          rtmpUrl: selectedUrl,
          bitrate: 1200 * 1024, // 1200 kbps
          androidUseOpenGL: false,
        );

        print('[StreamingMixin] RTMP推流调用完成，结果: $success');

        if (success) {
          isPushing.value = true;

          // 发送推流开始状态
          print('[StreamingMixin] 发送推流开始状态到服务器...');
          webSocketService.sendPushStatus('started');

          // 启动RTMP推流状态监控
          print('[StreamingMixin] 启动RTMP推流状态监控...');
          _startRtmpPushStatusMonitor();

          print('[StreamingMixin] ✅ RTMP推流已启动');
          ToastUtil.success('调度已开始');
        } else {
          print(
            '[StreamingMixin] ❌ RTMP推流启动失败: ${rtmpStreamingService.lastError.value}',
          );
          // 推流失败时，重置状态
          isPushing.value = false;
          isDispatched.value = false;
          pushUrl.value = '';

          ToastUtil.error('调度启动失败');
          webSocketService.sendPushStatus(
            'error',
            errMsg: rtmpStreamingService.lastError.value,
          );
        }
      } else {
        // WebRTC推流（备选方案）
        print('[StreamingMixin] ⚠️ WebRTC推流暂不支持，请使用RTMP');
        ToastUtil.warning('暂不支持WebRTC推流');
        webSocketService.sendPushStatus('error', errMsg: 'WebRTC推流暂不支持');
      }
    } catch (e, stackTrace) {
      print('[StreamingMixin] ❌ 推流过程异常: $e');
      print('[StreamingMixin] 异常堆栈: $stackTrace');
      ToastUtil.error('推流异常');
      webSocketService.sendPushStatus('error', errMsg: e.toString());
    } finally {
      // 延迟重置标志
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStartPush = false;
      });
    }
  }

  /// 处理推流停止指令
  Future<void> handleStopPush() async {
    // 防抖：如果正在处理停止推流，忽略重复调用
    if (_isHandlingStopPush) {
      print('[StreamingMixin] 正在处理停止推流，忽略重复调用');
      return;
    }

    _isHandlingStopPush = true;

    try {
      print('[StreamingMixin] ========== 收到停止推流指令 ==========');

      // 停止推流状态监控
      _stopPushStatusMonitor();

      // 停止RTMP推流（强制停止，确保状态完全重置）
      print('[StreamingMixin] 停止RTMP推流...');
      try {
        await rtmpStreamingService.stopStreaming();
      } catch (e) {
        print('[StreamingMixin] ⚠️ 停止推流异常: $e');
      }

      // 确保推流状态完全重置
      isPushing.value = false;
      rtmpStreamingService.isPushing.value = false;

      isDispatched.value = false;
      pushUrl.value = '';

      webSocketService.sendPushStatus('stopped');
      ToastUtil.info('调度已结束');

      print('[StreamingMixin] ✅ 停止推流完成');
    } finally {
      // 延迟重置标志
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStopPush = false;
      });
    }
  }

  /// 恢复推流（用于生命周期恢复）
  Future<bool> resumeStreaming(String savedPushUrl) async {
    print('[StreamingMixin] 检测到之前在推流，准备恢复推流...');
    print('[StreamingMixin] 推流地址: $savedPushUrl');

    // 再等待一下确保相机完全稳定
    await Future.delayed(const Duration(milliseconds: 500));

    // 检查是否收到了新的推流指令（通过 isDispatched 判断）
    if (!isDispatched.value) {
      print('[StreamingMixin] ⚠️ 已不在调度状态，取消恢复推流');
      return false;
    }

    // 尝试恢复推流（最多尝试 3 次）
    bool pushSuccess = false;
    for (int attempt = 1; attempt <= 3; attempt++) {
      print('[StreamingMixin] 尝试恢复推流 (第 $attempt 次)...');
      pushSuccess = await rtmpStreamingService.startStreaming(
        rtmpUrl: savedPushUrl,
      );

      if (pushSuccess) {
        break;
      } else {
        print('[StreamingMixin] ⚠️ 第 $attempt 次恢复推流失败');
        if (attempt < 3) {
          print('[StreamingMixin] 等待 1 秒后重试...');
          await Future.delayed(const Duration(seconds: 1));
        }
      }
    }

    if (pushSuccess) {
      isPushing.value = true;
      pushUrl.value = savedPushUrl;
      print('[StreamingMixin] ✅ 推流已恢复');

      ToastUtil.success('调度已自动恢复');

      // 重新启动推流状态监控
      _startRtmpPushStatusMonitor();

      // 通知服务器推流已恢复
      webSocketService.sendPushStatus('pushing', errMsg: '推流已恢复');
      return true;
    } else {
      // 最终无法恢复，提示用户
      print('[StreamingMixin] ❌ 推流恢复失败（已尝试3次）');
      ToastUtil.error('调度恢复失败，请联系调度中心');
      webSocketService.sendPushStatus('error', errMsg: '推流恢复失败');
      return false;
    }
  }

  /// 启动RTMP推流状态监控
  void _startRtmpPushStatusMonitor() {
    _stopPushStatusMonitor();

    // 每10秒上报一次推流状态（减少日志）
    _pushStatusTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (isPushing.value && isConnected.value) {
        // 只在整分钟时打印日志
        if (rtmpStreamingService.pushDuration.value % 60 == 0) {
          print(
            '[StreamingMixin] 上报RTMP推流状态: 推流中, 时长: ${rtmpStreamingService.formatPushDuration}',
          );
        }
        webSocketService.sendPushStatus('pushing', errMsg: '推流正常');

        // 同时上报推流统计信息
        webSocketService.send('PUSH_STATS', {
          'duration': rtmpStreamingService.pushDuration.value,
          'url': rtmpStreamingService.currentUrl ?? '',
          'status': 'normal',
          'type': 'rtmp',
          'videoBitrate': rtmpStreamingService.videoBitrate,
          'audioBitrate': rtmpStreamingService.audioBitrate,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      } else {
        // 如果推流已停止，停止监控
        _stopPushStatusMonitor();
      }
    });
  }

  /// 停止推流状态监控
  void _stopPushStatusMonitor() {
    _pushStatusTimer?.cancel();
    _pushStatusTimer = null;
  }

  /// 清理推流资源
  void disposeStreaming() {
    print('[StreamingMixin] 清理推流资源...');
    _stopPushStatusMonitor();

    // 停止RTMP推流
    if (isPushing.value && rtmpStreamingService.isPushing.value) {
      rtmpStreamingService.stopStreaming();
    }
  }
}
