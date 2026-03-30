import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../../services/location_service.dart';
import '../../../../services/permission_service.dart';
import '../../../../services/audio_recorder_service.dart';
import '../../../../services/file_storage_service.dart';
import '../../../../services/websocket_service.dart';
import '../../../../services/enforcement_session_service.dart';
import '../../../../services/file_upload_service.dart';
import '../../../../services/rtmp_streaming_service.dart';
import '../../../../services/audio_player_service.dart';
import '../../../../services/audio_mode_service.dart';
import '../../../../services/voice_announcement_service.dart';
import '../../../../core/utils/toast_util.dart';
import 'camera_controller_mixin.dart';
import 'streaming_controller_mixin.dart';
import 'intercom_controller_mixin.dart';
import 'recording_controller_mixin.dart';
import 'websocket_controller_mixin.dart';
import 'lifecycle_controller_mixin.dart';
import '../../../../core/utils/app_logger.dart';

/// 实时执法主控制器
/// 使用 Mixin 模式组合各个功能模块
class RealtimeEnforcementController extends GetxController
    with
        WidgetsBindingObserver,
        CameraControllerMixin,
        StreamingControllerMixin,
        IntercomControllerMixin,
        RecordingControllerMixin,
        WebSocketControllerMixin,
        LifecycleControllerMixin {
  // ==================== 服务依赖 ====================
  @override
  final locationService = Get.find<LocationService>();

  final permissionService = Get.find<PermissionService>();

  @override
  late AudioRecorderService audioRecorderService;

  @override
  late FileStorageService fileStorageService;

  @override
  late WebSocketService webSocketService;

  @override
  late EnforcementSessionService sessionService;

  late FileUploadService uploadService;

  @override
  late RtmpStreamingService rtmpStreamingService;

  @override
  late AudioPlayerService audioPlayerService;

  @override
  late AudioModeService audioModeService;

  @override
  late VoiceAnnouncementService voiceService;

  // ==================== 当前时间 ====================
  final currentTime = ''.obs;

  // ==================== 生命周期 ====================
  @override
  void onInit() {
    super.onInit();

    // 重置状态标志
    isInitializationFailed.value = false;
    isCameraInitialized.value = false;
    // 注册生命周期观察者
    WidgetsBinding.instance.addObserver(this);
    _initializeServices();
  }

  @override
  void onClose() {
    // 移除生命周期观察者
    WidgetsBinding.instance.removeObserver(this);
    _cleanup();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // 委托给 LifecycleControllerMixin 处理
    handleAppLifecycleStateChanged(state);
  }

  // ==================== 初始化 ====================
  Future<void> _initializeServices() async {
    try {
      // 初始化不需要权限的服务
      audioRecorderService = Get.put(AudioRecorderService());
      fileStorageService = Get.put(FileStorageService());
      webSocketService = Get.put(WebSocketService());
      sessionService = Get.put(EnforcementSessionService());
      uploadService = Get.put(FileUploadService());
      rtmpStreamingService = Get.put(RtmpStreamingService());
      audioPlayerService = Get.put(AudioPlayerService());
      audioModeService = Get.put(AudioModeService());
      voiceService = Get.put(VoiceAnnouncementService());

      // 等待音频播放器完全初始化（最多等待3秒）
      int waitCount = 0;
      while (!audioPlayerService.isInitialized.value && waitCount < 30) {
        await Future.delayed(const Duration(milliseconds: 100));
        waitCount++;
      }
      if (audioPlayerService.isInitialized.value) {
      } else {
        AppLogger.w('音频播放器初始化超时，但继续运行');
      }

      // 设置权限请求标志
      setRequestingPermissions(true);

      // 请求所有权限，如果有任何一项被拒绝，则退出页面
      final allGranted = await permissionService
          .requestRealtimeEnforcementPermissions();

      if (!allGranted) {
        // 清除权限请求标志
        setRequestingPermissions(false);

        AppLogger.e('权限未完全授予，准备返回首页');
        // 标记初始化失败
        isInitializationFailed.value = true;

        // 等待一下，让UI显示"正在返回..."
        await Future.delayed(const Duration(milliseconds: 200));

        // 返回首页
        Get.back();

        return;
      }

      // 权限授予后，初始化RTMP推流服务（会自动初始化相机）
      final cameraInitSuccess = await initializeCamera();

      // 相机初始化完成后，清除权限请求标志
      setRequestingPermissions(false);

      if (!cameraInitSuccess) {
        AppLogger.w('相机初始化失败');
        await Future.delayed(const Duration(seconds: 1));
        Get.back();
        return;
      }

      // 开始GPS定位（非阻塞）
      startLocationTracking().catchError((e) {
        AppLogger.w('GPS定位失败: $e');
      });

      // 更新时间
      _startTimeUpdate();

      // 连接WebSocket（非阻塞）
      connectWebSocket();

      // 注册WebSocket消息处理
      _registerWebSocketHandlers();
    } catch (e, stackTrace) {
      AppLogger.e('初始化过程出错', error: e, stackTrace: stackTrace);
      Get.snackbar('初始化错误', '初始化失败: $e', duration: const Duration(seconds: 2));
      await Future.delayed(const Duration(seconds: 2));
      Get.back();
    }
  }

  /// 注册WebSocket消息处理
  void _registerWebSocketHandlers() {
    registerWebSocketHandlers(
      onStartPush: (message) => handleStartPush(message),
      onStopPush: () => handleStopPush(),
      onStartTalk: (message) => handleStartTalk(message),
      onStopTalk: () => handleStopTalk(),
      onTakePhoto: () => takePhoto(),
      onStartRecord: () {
        if (!isRecordingVideo.value) toggleVideoRecording();
      },
      onStopRecord: () {
        if (isRecordingVideo.value) toggleVideoRecording();
      },
    );
  }

  // ==================== 时间更新 ====================
  void _startTimeUpdate() {
    _updateTime();
    Future.delayed(const Duration(seconds: 1), _startTimeUpdate);
  }

  void _updateTime() {
    final now = DateTime.now();
    currentTime.value =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
  }

  // ==================== 文件上传 ====================
  /// 上传所有未上传的文件
  Future<void> uploadAllFiles() async {
    try {
      ToastUtil.info('开始上传文件...');

      final files = fileStorageService.getAllFiles();
      final result = await uploadService.batchUploadFiles(files);

      final failed = result['failed'] as int;

      if (failed == 0) {
        ToastUtil.success('文件上传成功');
      } else {
        ToastUtil.warning('部分文件上传失败');
      }
    } catch (e, stackTrace) {
      AppLogger.e('上传文件失败: $e', error: e, stackTrace: stackTrace);
      ToastUtil.error('文件上传失败');
    }
  }

  // ==================== 会话信息 ====================
  /// 获取会话文件数量
  int get sessionFileCount => sessionService.fileCount;

  /// 获取会话时长
  String get sessionDuration => sessionService.formatSessionDuration;

  // ==================== 清理资源 ====================
  void _cleanup() {
    // 恢复竖屏模式
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // 清理各个模块的资源
    disposeLifecycle();
    disposeStreaming();
    disposeIntercom();
    disposeRecording();
    disposeCamera();
    disposeWebSocket(); // 完全断开 WebSocket

    // 删除服务实例，确保下次进入时重新创建
    Get.delete<AudioRecorderService>(force: true);
    Get.delete<FileStorageService>(force: true);
    Get.delete<WebSocketService>(force: true);
    Get.delete<EnforcementSessionService>(force: true);
    Get.delete<FileUploadService>(force: true);
    Get.delete<RtmpStreamingService>(force: true);
    Get.delete<AudioPlayerService>(force: true);
    Get.delete<AudioModeService>(force: true);
    Get.delete<VoiceAnnouncementService>(force: true);
  }
}
