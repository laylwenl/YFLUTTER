import 'dart:async';
import 'package:get/get.dart';
import 'package:rtmp_streaming/camera.dart';

/// RTMP推流服务
/// 使用 rtmp_streaming 插件实现：预览 + 拍照 + 录像 + RTMP推流
class RtmpStreamingService extends GetxService {
  // 相机控制器（rtmp_streaming 的 CameraController）
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  CameraDescription? _currentCamera;

  // 推流状态
  final isPushing = false.obs;
  final isRecording = false.obs;
  final pushStatus = ''.obs;
  final lastError = ''.obs;

  // 推流统计
  final pushDuration = 0.obs;
  Timer? _pushTimer;
  String? _currentUrl;

  /// 初始化服务
  Future<bool> initialize() async {
    try {
      print('[RTMP] 初始化推流服务...');

      // 1. 获取可用相机列表
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        print('[RTMP] ❌ 未找到可用相机');
        return false;
      }

      // 2. 选择后置摄像头
      _currentCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      // 3. 创建相机控制器（rtmp_streaming 的构造函数）
      _controller = CameraController(
        ResolutionPreset.high,
        enableAudio: true,
        androidUseOpenGL: false, // 避免黑屏问题
      );

      // 4. 初始化相机（需要传入 CameraDescription）
      await _controller!.initialize(_currentCamera!);
      print('[RTMP] ✅ 相机初始化成功');

      // 5. 添加事件监听
      _controller!.addListener(_onCameraEvent);

      print('[RTMP] ✅ 服务初始化完成');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 初始化异常: $e');
      lastError.value = e.toString();
      return false;
    }
  }

  /// 相机事件监听
  void _onCameraEvent() {
    if (_controller?.value.event != null) {
      final event = _controller!.value.event as Map<dynamic, dynamic>;
      final eventType = event['eventType'] as String;
      print('[RTMP] 相机事件: $eventType');

      if (eventType == 'error' || eventType == 'rtmp_stopped') {
        print('[RTMP] ❌ 推流错误: ${_controller!.value.errorDescription}');
        lastError.value = _controller!.value.errorDescription ?? '未知错误';
        if (isPushing.value) {
          isPushing.value = false;
          _stopPushTimer();
        }
      }
    }
  }

  /// 开始RTMP推流
  Future<bool> startStreaming({
    required String rtmpUrl,
    int bitrate = 1200 * 1024,
    bool androidUseOpenGL = false,
  }) async {
    try {
      if (isPushing.value) {
        print('[RTMP] ⚠️ 推流已在进行中');
        return false;
      }

      if (_controller == null || !(_controller!.value.isInitialized ?? false)) {
        print('[RTMP] ❌ 相机未初始化');
        return false;
      }

      if (_controller!.value.isStreamingVideoRtmp ?? false) {
        print('[RTMP] ⚠️ 已在推流中');
        return false;
      }

      print('[RTMP] ========== 开始RTMP推流 ==========');
      print('[RTMP] URL: $rtmpUrl');

      _currentUrl = rtmpUrl;
      pushStatus.value = '正在连接...';

      // 开始推流
      await _controller!.startVideoStreaming(rtmpUrl);

      isPushing.value = true;
      pushStatus.value = '推流中';
      pushDuration.value = 0;
      _startPushTimer();

      print('[RTMP] ✅ RTMP推流已启动');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 推流启动异常: $e');
      lastError.value = e.toString();
      isPushing.value = false;
      return false;
    }
  }

  /// 停止RTMP推流
  Future<bool> stopStreaming() async {
    try {
      print('[RTMP] ========== 停止推流 ==========');

      if (_controller != null) {
        await _controller!.stopVideoStreaming();
      }

      _stopPushTimer();
      isPushing.value = false;
      pushStatus.value = '';
      pushDuration.value = 0;
      _currentUrl = null;

      print('[RTMP] ✅ 推流停止成功');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 推流停止失败: $e');
      isPushing.value = false;
      return false;
    }
  }

  /// 开始录像（本地录制）
  Future<bool> startVideoRecording(String savePath) async {
    try {
      if (_controller == null || !(_controller!.value.isInitialized ?? false)) {
        return false;
      }

      if (_controller!.value.isRecordingVideo ?? false) {
        print('[RTMP] ⚠️ 已在录像中');
        return false;
      }

      await _controller!.startVideoRecording(savePath);
      isRecording.value = true;
      print('[RTMP] ✅ 开始录像: $savePath');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 开始录像失败: $e');
      return false;
    }
  }

  /// 停止录像
  Future<String?> stopVideoRecording() async {
    try {
      if (_controller == null) {
        return null;
      }

      if (!(_controller!.value.isRecordingVideo ?? false)) {
        print('[RTMP] ⚠️ 未在录像中');
        return null;
      }

      await _controller!.stopVideoRecording();
      isRecording.value = false;
      print('[RTMP] ✅ 停止录像');
      // rtmp_streaming 的 stopVideoRecording 返回 void，所以我们返回之前保存的路径
      return null; // 调用者需要自己管理路径
    } catch (e) {
      print('[RTMP] ❌ 停止录像失败: $e');
      return null;
    }
  }

  /// 开始录像并推流（同时进行）
  Future<bool> startVideoRecordingAndStreaming({
    required String filePath,
    required String rtmpUrl,
    int bitrate = 1200 * 1024,
    bool androidUseOpenGL = false,
  }) async {
    try {
      if (_controller == null || !(_controller!.value.isInitialized ?? false)) {
        print('[RTMP] ❌ 相机未初始化');
        return false;
      }

      print('[RTMP] ========== 开始录像+推流 ==========');
      print('[RTMP] 文件: $filePath');
      print('[RTMP] URL: $rtmpUrl');

      _currentUrl = rtmpUrl;

      await _controller!.startVideoRecordingAndStreaming(filePath, rtmpUrl);

      isPushing.value = true;
      isRecording.value = true;
      pushStatus.value = '推流+录像中';
      pushDuration.value = 0;
      _startPushTimer();

      print('[RTMP] ✅ 录像+推流已启动');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 录像+推流启动异常: $e');
      lastError.value = e.toString();
      return false;
    }
  }

  /// 停止所有操作（推流+录像）
  Future<bool> stopEverything() async {
    try {
      print('[RTMP] ========== 停止所有操作 ==========');

      if (_controller != null) {
        await _controller!.stopRecordingOrStreaming();
      }

      _stopPushTimer();
      isPushing.value = false;
      isRecording.value = false;
      pushStatus.value = '';
      pushDuration.value = 0;
      _currentUrl = null;

      print('[RTMP] ✅ 所有操作已停止');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 停止操作失败: $e');
      return false;
    }
  }

  /// 拍照
  Future<String?> takeSnapshot(String savePath) async {
    try {
      if (_controller == null || !(_controller!.value.isInitialized ?? false)) {
        return null;
      }

      // rtmp_streaming 的 takePicture 需要传入路径
      await _controller!.takePicture(savePath);
      print('[RTMP] ✅ 拍照成功: $savePath');
      return savePath;
    } catch (e) {
      print('[RTMP] ❌ 拍照失败: $e');
      return null;
    }
  }

  /// 切换摄像头
  Future<bool> switchCamera() async {
    try {
      if (_cameras.length < 2) {
        print('[RTMP] ⚠️ 只有一个摄像头，无法切换');
        return false;
      }

      print('[RTMP] 切换摄像头...');

      // 确定目标摄像头
      final currentDirection =
          _currentCamera?.lensDirection ?? CameraLensDirection.back;
      final targetDirection = currentDirection == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      final targetCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == targetDirection,
        orElse: () => _cameras.first,
      );

      // rtmp_streaming 的 switchCamera 使用相机名称
      await _controller!.switchCamera(targetCamera.name ?? '');
      _currentCamera = targetCamera;

      print('[RTMP] ✅ 摄像头切换成功');
      return true;
    } catch (e) {
      print('[RTMP] ❌ 摄像头切换异常: $e');
      return false;
    }
  }

  /// 切换音频
  Future<bool> switchAudio(bool enable) async {
    try {
      if (_controller != null) {
        await _controller!.switchAudio(enable);
        print('[RTMP] ✅ 音频已${enable ? "启用" : "禁用"}');
        return true;
      }
      return false;
    } catch (e) {
      print('[RTMP] ❌ 切换音频失败: $e');
      return false;
    }
  }

  /// 切换闪光灯
  Future<bool> switchFlashLight(bool enable) async {
    try {
      if (_controller != null) {
        await _controller!.switchFlashLight(enable);
        print('[RTMP] ✅ 闪光灯已${enable ? "打开" : "关闭"}');
        return true;
      }
      return false;
    } catch (e) {
      print('[RTMP] ❌ 切换闪光灯失败: $e');
      return false;
    }
  }

  void _startPushTimer() {
    _stopPushTimer();
    _pushTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isPushing.value) {
        pushDuration.value++;
      }
    });
  }

  void _stopPushTimer() {
    _pushTimer?.cancel();
    _pushTimer = null;
  }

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

  String? get currentUrl => _currentUrl;

  /// 获取相机控制器（用于预览）
  CameraController? get controller => _controller;

  /// 相机是否已初始化
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  /// 推流统计信息
  int get videoBitrate => 0; // rtmp_streaming 不提供此信息
  int get audioBitrate => 0; // rtmp_streaming 不提供此信息

  Future<void> dispose() async {
    if (isPushing.value || isRecording.value) {
      await stopEverything();
    }

    _stopPushTimer();

    try {
      _controller?.removeListener(_onCameraEvent);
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
