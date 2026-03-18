import 'dart:async';
import 'package:get/get.dart';
import 'package:rtmp_streaming/camera.dart';

/// RTMP推流服务（使用rtmp_streaming插件）
class RtmpStreamingService extends GetxService {
  CameraController? _controller;

  final isPushing = false.obs;
  final pushStatus = ''.obs;
  final lastError = ''.obs;

  // 推流统计
  final pushDuration = 0.obs;
  final videoBitrate = 0.obs; // kbps
  final audioBitrate = 0.obs; // kbps
  Timer? _pushTimer;
  String? _currentUrl;

  // 相机列表
  List<CameraDescription> _cameras = [];
  CameraDescription? _currentCamera;

  /// 初始化RTMP推流
  Future<bool> initialize() async {
    try {
      print('[RTMP] 初始化RTMP推流服务...');

      // 获取可用相机
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        print('[RTMP] ❌ 未找到可用相机');
        lastError.value = '未找到可用相机';
        return false;
      }

      // 选择后置摄像头
      _currentCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      // 创建控制器（注意：第一个参数是 ResolutionPreset）
      _controller = CameraController(
        ResolutionPreset.high,
        enableAudio: true,
        androidUseOpenGL: true,
      );

      // 初始化控制器（传入相机描述）
      await _controller!.initialize(_currentCamera!);

      // 等待预览尺寸准备好（确保 aspectRatio 有效）
      print('[RTMP] 等待预览尺寸准备...');
      final previewReady = await _waitForPreviewSize(maxWaitSeconds: 3);

      if (!previewReady) {
        print('[RTMP] ⚠️ 预览尺寸未准备好，但继续初始化');
      } else {
        final aspectRatio = _controller!.value.aspectRatio;
        print('[RTMP] ✅ 预览尺寸已准备好，aspectRatio: $aspectRatio');
      }

      // 监听事件
      _controller!.addListener(_onCameraEvent);

      print('[RTMP] ✅ RTMP推流服务初始化成功');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 初始化异常: $e');
      lastError.value = e.toString();
      return false;
    }
  }

  /// 等待预览尺寸准备好
  Future<bool> _waitForPreviewSize({int maxWaitSeconds = 3}) async {
    if (_controller == null) return false;

    final maxAttempts = maxWaitSeconds * 4; // 每次等待 250ms
    for (int i = 0; i < maxAttempts; i++) {
      // 检查预览尺寸和 aspectRatio
      if (_controller!.value.previewSize != null &&
          _controller!.value.aspectRatio > 0) {
        return true;
      }

      await Future.delayed(const Duration(milliseconds: 250));
    }

    return false;
  }

  /// 相机事件监听
  void _onCameraEvent() {
    if (_controller?.value.event != null) {
      final event = _controller!.value.event as Map<dynamic, dynamic>;
      final eventType = event['eventType'] as String;

      print('[RTMP] 相机事件: $eventType');

      if (eventType == 'error' || eventType == 'rtmp_stopped') {
        lastError.value = _controller!.value.errorDescription ?? '未知错误';
        print('[RTMP] ❌ 推流错误: ${lastError.value}');

        if (isPushing.value) {
          isPushing.value = false;
          pushStatus.value = '推流失败';
          _stopPushTimer();
        }
      }
    }
  }

  /// 检查 Surface 是否准备好
  Future<bool> _waitForSurfaceReady({int maxWaitSeconds = 5}) async {
    print('[RTMP] 检查 Surface 状态...');

    if (_controller == null) {
      print('[RTMP] ❌ 控制器为空');
      return false;
    }

    // 检查控制器是否初始化
    if (!(_controller!.value.isInitialized ?? false)) {
      print('[RTMP] ❌ 控制器未初始化');
      return false;
    }

    // 等待 Surface 准备（检查预览尺寸是否可用）
    final maxAttempts = maxWaitSeconds * 2; // 每次等待 500ms
    for (int i = 0; i < maxAttempts; i++) {
      // 检查预览尺寸（表示 Surface 已准备好）
      if (_controller!.value.previewSize != null) {
        print('[RTMP] ✅ Surface 已准备好 (尝试 ${i + 1}/$maxAttempts)');
        return true;
      }

      if (i == 0) {
        print('[RTMP] Surface 未准备好，等待中...');
      }

      await Future.delayed(const Duration(milliseconds: 500));
    }

    print('[RTMP] ⚠️ Surface 等待超时 (${maxWaitSeconds}秒)');
    return false;
  }

  /// 开始RTMP推流
  Future<bool> startStreaming({
    required String rtmpUrl,
    int width = 1280,
    int height = 720,
    int fps = 25,
    int videoBitrate = 1200, // kbps
    int audioBitrate = 128, // kbps
    int audioSampleRate = 44100,
  }) async {
    try {
      if (isPushing.value) {
        print('[RTMP] ⚠️ 推流已在进行中，尝试先停止旧推流...');
        try {
          await stopStreaming();
          await Future.delayed(const Duration(milliseconds: 500));
        } catch (e) {
          print('[RTMP] ⚠️ 停止旧推流失败: $e');
        }
      }

      if (_controller == null) {
        print('[RTMP] ❌ 控制器为空');
        lastError.value = '控制器未初始化';
        return false;
      }

      // 检查控制器状态，如果未初始化则重新初始化
      if (!(_controller!.value.isInitialized ?? false)) {
        print('[RTMP] ⚠️ 控制器未初始化，尝试重新初始化...');

        if (_currentCamera == null) {
          print('[RTMP] ❌ 没有可用的相机');
          lastError.value = '没有可用的相机';
          return false;
        }

        try {
          await _controller!.initialize(_currentCamera!);
          print('[RTMP] ✅ 控制器重新初始化成功');

          // 等待一下确保初始化完成
          await Future.delayed(const Duration(milliseconds: 1000));
        } catch (e) {
          print('[RTMP] ❌ 控制器重新初始化失败: $e');
          lastError.value = '控制器初始化失败: $e';
          return false;
        }
      }

      print('[RTMP] ========== 开始RTMP推流 ==========');
      print('[RTMP] URL: $rtmpUrl');
      print('[RTMP] 分辨率: ${width}x$height');
      print('[RTMP] 帧率: ${fps}fps');
      print('[RTMP] 视频码率: ${videoBitrate}kbps');
      print('[RTMP] 音频码率: ${audioBitrate}kbps');

      _currentUrl = rtmpUrl;
      pushStatus.value = '正在连接...';

      // 等待 Surface 准备好（最多等待 5 秒）
      final surfaceReady = await _waitForSurfaceReady(maxWaitSeconds: 5);

      if (!surfaceReady) {
        print('[RTMP] ❌ Surface 未准备好，无法推流');
        lastError.value = 'Surface 未准备好，请稍后重试';
        pushStatus.value = '推流失败';
        return false;
      }

      // 再等待一下确保 Surface 完全稳定
      print('[RTMP] Surface 已准备好，等待稳定...');
      await Future.delayed(const Duration(milliseconds: 500));

      // 开始推流
      print('[RTMP] 开始推流...');
      await _controller!.startVideoStreaming(
        rtmpUrl,
        bitrate: videoBitrate * 1024, // 转换为bps
        androidUseOpenGL: true,
      );

      // 等待推流启动
      print('[RTMP] 等待推流启动...');
      await Future.delayed(const Duration(milliseconds: 2000));

      // 检查推流状态
      final isStreaming = _controller!.value.isStreamingVideoRtmp ?? false;

      if (isStreaming) {
        isPushing.value = true;
        pushStatus.value = '推流中';
        pushDuration.value = 0;

        // 启动推流计时器
        _startPushTimer();

        print('[RTMP] ✅ RTMP推流已启动');
        return true;
      } else {
        print('[RTMP] ❌ RTMP推流启动失败');
        pushStatus.value = '推流失败';
        lastError.value = 'RTMP推流启动失败';
        return false;
      }
    } catch (e) {
      print('[RTMP] ❌ 推流启动异常: $e');
      lastError.value = e.toString();
      pushStatus.value = '推流失败';
      isPushing.value = false;
      return false;
    }
  }

  /// 停止RTMP推流
  Future<bool> stopStreaming() async {
    try {
      print('[RTMP] ========== 停止推流 ==========');
      print('[RTMP] 总推流时长: $formatPushDuration');

      if (_controller != null) {
        try {
          await _controller!.stopVideoStreaming();
          print('[RTMP] 推流已停止');
        } catch (e) {
          print('[RTMP] ⚠️ 停止推流异常: $e');
        }
      }

      // 等待一下确保推流完全停止
      await Future.delayed(const Duration(milliseconds: 300));

      // 清理所有推流相关状态
      _stopPushTimer();
      isPushing.value = false;
      pushStatus.value = '';
      pushDuration.value = 0;
      _currentUrl = null;
      lastError.value = '';

      print('[RTMP] ✅ 推流停止成功');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 推流停止失败: $e');
      lastError.value = e.toString();
      // 即使异常也要清理状态
      isPushing.value = false;
      return false;
    }
  }

  /// 切换摄像头
  Future<bool> switchCamera() async {
    try {
      print('[RTMP] 切换摄像头...');

      if (_controller == null || _cameras.length < 2) {
        print('[RTMP] ❌ 无法切换摄像头');
        return false;
      }

      // 找到另一个摄像头
      final currentDirection =
          _currentCamera?.lensDirection ?? CameraLensDirection.back;
      final targetDirection = currentDirection == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      final targetCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == targetDirection,
        orElse: () => _cameras.first,
      );

      // 切换摄像头
      await _controller!.switchCamera(targetCamera.name!);
      _currentCamera = targetCamera;

      print('[RTMP] ✅ 摄像头切换成功');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 摄像头切换异常: $e');
      return false;
    }
  }

  /// 设置静音
  Future<bool> setMuted(bool muted) async {
    try {
      if (_controller == null) return false;

      await _controller!.switchAudio(!muted);
      return true;
    } catch (e) {
      print('[RTMP] ❌ 设置静音失败: $e');
      return false;
    }
  }

  /// 拍照（Android专用）
  Future<String?> takeSnapshot(String savePath) async {
    try {
      if (_controller == null) return null;

      await _controller!.takePicture(savePath);
      return savePath;
    } catch (e) {
      print('[RTMP] ❌ 拍照失败: $e');
      return null;
    }
  }

  /// 启动推流计时器
  void _startPushTimer() {
    _stopPushTimer();
    _pushTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isPushing.value) {
        pushDuration.value++;

        // 每30秒输出一次推流状态（减少日志）
        if (pushDuration.value % 30 == 0) {
          print('[RTMP] 推流中... 已推流 ${pushDuration.value} 秒');
          print('[RTMP] 推流地址: $_currentUrl');
        }
      }
    });
  }

  /// 停止推流计时器
  void _stopPushTimer() {
    _pushTimer?.cancel();
    _pushTimer = null;
  }

  /// 获取推流时长（格式化）
  String get formatPushDuration {
    final duration = pushDuration.value;
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  /// 获取当前推流URL
  String? get currentUrl => _currentUrl;

  /// 获取相机控制器（用于预览）
  CameraController? get controller => _controller;

  /// 释放资源
  Future<void> dispose() async {
    if (isPushing.value) {
      await stopStreaming();
    }

    _stopPushTimer();

    try {
      await _controller?.dispose();
      _controller = null;
    } catch (e) {
      print('[RTMP] 释放资源失败: $e');
    }
  }

  @override
  void onClose() {
    dispose();
    super.onClose();
  }
}
