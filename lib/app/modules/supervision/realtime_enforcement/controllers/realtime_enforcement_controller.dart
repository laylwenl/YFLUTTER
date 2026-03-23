import 'dart:async';
import 'dart:convert'; // 用于 JSON 编码
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:rtmp_streaming/camera.dart';
import '../../../../data/models/enforcement_file.dart';
import '../../../../services/location_service.dart';
import '../../../../services/permission_service.dart';
import '../../../../services/audio_recorder_service.dart';
import '../../../../services/file_storage_service.dart';
import '../../../../services/websocket_service.dart';
import '../../../../services/enforcement_session_service.dart';
import '../../../../services/file_upload_service.dart';
import '../../../../services/rtmp_streaming_service.dart'; // 使用RTMP推流服务
import '../../../../services/audio_player_service.dart'; // 音频播放服务（对讲接收）
import '../../../../services/audio_mode_service.dart'; // 音频模式服务（回声消除）
import '../../../../services/voice_announcement_service.dart'; // 语音播报服务
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/toast_util.dart'; // Toast 工具类
import '../../../../controllers/auth_controller.dart';

class RealtimeEnforcementController extends GetxController
    with WidgetsBindingObserver {
  // 服务
  final locationService = Get.find<LocationService>();
  final permissionService = Get.find<PermissionService>();
  late AudioRecorderService audioRecorderService;
  late FileStorageService fileStorageService;
  late WebSocketService webSocketService;
  late EnforcementSessionService sessionService;
  late FileUploadService uploadService;
  late RtmpStreamingService rtmpStreamingService; // 使用RTMP推流服务
  late AudioPlayerService audioPlayerService; // 音频播放服务（对讲接收）
  late AudioModeService audioModeService; // 音频模式服务（回声消除）
  late VoiceAnnouncementService voiceService; // 语音播报服务

  // 相机控制器（通过rtmpStreamingService获取）
  CameraController? get cameraController => rtmpStreamingService.controller;
  final isCameraInitialized = false.obs;
  final isInitializationFailed = false.obs; // 初始化失败标志

  // 推流状态
  final isPushing = false.obs;
  final pushUrl = ''.obs;
  final networkStatus = '未连接'.obs;
  final networkColor = RxString('#999999');

  // WebSocket状态
  final isConnected = false.obs;
  final deviceId = ''.obs;
  final isDispatched = false.obs; // 是否被调度

  // 对讲状态
  final isTalking = false.obs;
  final talkStatus = ''.obs;

  // 防抖标志
  bool _isHandlingStopTalk = false;
  bool _isHandlingStartTalk = false;
  bool _isHandlingStartPush = false;
  bool _isHandlingStopPush = false;

  // 录制状态
  final isRecordingVideo = false.obs;
  final isRecordingAudio = false.obs;
  final recordDuration = 0.obs;
  final videoRecordDuration = 0.obs; // 录像时长（秒）
  String? _currentVideoPath; // 当前录制的视频路径

  // 相机位置
  final cameraPosition = CameraLensDirection.back.obs;

  // 当前时间
  final currentTime = ''.obs;

  // GPS定时上报
  Timer? _gpsTimer;
  Timer? _pushStatusTimer;
  Timer? _videoRecordTimer; // 录像计时器

  // 生命周期恢复防抖
  bool _isResuming = false;
  Timer? _resumeDebounceTimer;
  bool _isFirstLaunch = true; // 标记是否首次启动
  bool _isRequestingPermissions = false; // 标记是否正在请求权限

  // 恢复状态（用于界面显示）
  final isRecovering = false.obs;

  @override
  void onInit() {
    super.onInit();
    print('[Controller] ========== 控制器初始化开始 ==========');
    // 重置状态标志
    isInitializationFailed.value = false;
    isCameraInitialized.value = false;
    // 注册生命周期观察者
    WidgetsBinding.instance.addObserver(this);
    _initializeServices();
  }

  @override
  void onClose() {
    print('[Controller] ========== 控制器销毁 ==========');
    // 移除生命周期观察者
    WidgetsBinding.instance.removeObserver(this);
    _cleanup();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    print('[Controller] ========== 应用生命周期变化: $state ==========');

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
        print('[Controller] 应用处于非活动状态（忽略）');
        break;
      case AppLifecycleState.detached:
        // 应用即将终止
        print('[Controller] 应用即将终止');
        break;
      case AppLifecycleState.hidden:
        // 应用被隐藏
        print('[Controller] 应用被隐藏');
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
      print('[Controller] 首次启动，忽略 resumed 事件');
      _isFirstLaunch = false;
      return;
    }

    // 取消之前的定时器
    _cancelResumeDebounce();

    // 如果正在恢复中，忽略
    if (_isResuming) {
      print('[Controller] 正在恢复中，忽略重复触发');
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
      print('[Controller] 正在请求权限,忽略恢复事件');
      return;
    }

    // 设置恢复标志，防止重复执行
    if (_isResuming) {
      print('[Controller] 已在恢复中，跳过');
      return;
    }

    _isResuming = true;
    isRecovering.value = true; // 设置恢复状态，界面显示"正在恢复相机..."

    try {
      print('[Controller] 应用恢复到前台，检查相机和推流状态...');

      // 记录推流状态
      final wasPushing = isPushing.value;
      final savedPushUrl = pushUrl.value;

      // 如果正在推流，先停止推流
      if (wasPushing && rtmpStreamingService.isPushing.value) {
        print('[Controller] 先停止推流以释放相机资源...');
        try {
          await rtmpStreamingService.stopStreaming();
          isPushing.value = false;
          print('[Controller] ✅ 推流已停止');
        } catch (e) {
          print('[Controller] ⚠️ 停止推流失败: $e');
        }

        // 等待资源完全释放
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // 强制重新初始化相机
      print('[Controller] 强制重新初始化相机...');

      // 先释放旧的控制器
      if (cameraController != null) {
        try {
          await cameraController!.dispose();
          print('[Controller] 旧相机控制器已释放');
        } catch (e) {
          print('[Controller] 释放旧控制器失败: $e');
        }
      }

      // 等待一下让系统完全释放相机资源
      await Future.delayed(const Duration(milliseconds: 1500));

      // 重新初始化（最多尝试 3 次）
      bool rtmpInitialized = false;
      for (int attempt = 1; attempt <= 3; attempt++) {
        print('[Controller] 尝试初始化相机 (第 $attempt 次)...');
        rtmpInitialized = await rtmpStreamingService.initialize();

        if (rtmpInitialized) {
          break;
        } else {
          print('[Controller] ⚠️ 第 $attempt 次初始化失败');
          if (attempt < 3) {
            print('[Controller] 等待 1 秒后重试...');
            await Future.delayed(const Duration(seconds: 1));
          }
        }
      }

      if (rtmpInitialized) {
        // 不改变 isCameraInitialized 状态，避免界面闪烁显示"相机不可用"
        // 界面会自动使用新的相机控制器
        print('[Controller] ✅ 相机重新初始化成功');

        // 等待相机完全准备好
        await Future.delayed(const Duration(milliseconds: 1000));
      } else {
        print('[Controller] ❌ 相机重新初始化失败');
        isRecovering.value = false; // 恢复失败，清除恢复状态
        Get.snackbar('提示', '相机初始化失败，请重启应用');
        return;
      }

      // 如果之前在推流，重新开始推流
      if (wasPushing && savedPushUrl.isNotEmpty) {
        print('[Controller] 检测到之前在推流，准备恢复推流...');
        print('[Controller] 推流地址: $savedPushUrl');

        // 再等待一下确保相机完全稳定
        await Future.delayed(const Duration(milliseconds: 500));

        // 检查是否收到了新的推流指令（通过 isDispatched 判断）
        if (!isDispatched.value) {
          print('[Controller] ⚠️ 已不在调度状态，取消恢复推流');
          return;
        }

        // 尝试恢复推流（最多尝试 3 次）
        bool pushSuccess = false;
        for (int attempt = 1; attempt <= 3; attempt++) {
          print('[Controller] 尝试恢复推流 (第 $attempt 次)...');
          pushSuccess = await rtmpStreamingService.startStreaming(
            rtmpUrl: savedPushUrl,
          );

          if (pushSuccess) {
            break;
          } else {
            print('[Controller] ⚠️ 第 $attempt 次恢复推流失败');
            if (attempt < 3) {
              print('[Controller] 等待 1 秒后重试...');
              await Future.delayed(const Duration(seconds: 1));
            }
          }
        }

        if (pushSuccess) {
          isPushing.value = true;
          pushUrl.value = savedPushUrl;
          networkStatus.value = '推流中';
          networkColor.value = '#00FF00';
          print('[Controller] ✅ 推流已恢复');

          ToastUtil.success('调度已自动恢复');

          // 重新启动推流状态监控
          _startRtmpPushStatusMonitor();

          // 通知服务器推流已恢复
          webSocketService.sendPushStatus('pushing', errMsg: '推流已恢复');
        } else {
          // 最终无法恢复，提示用户
          print('[Controller] ❌ 推流恢复失败（已尝试3次）');
          ToastUtil.error('调度恢复失败，请联系调度中心');
          webSocketService.sendPushStatus('error', errMsg: '推流恢复失败');
        }
      } else {
        print('[Controller] 之前未在推流，无需恢复');
      }

      // 恢复对讲（如果之前在对讲）
      if (isTalking.value && audioPlayerService.currentUrl != null) {
        print('[Controller] 检测到之前在对讲，准备恢复对讲...');

        // 先启用对讲模式（AEC）
        await audioModeService.enableIntercomMode();

        final success = await audioPlayerService.startPlaying(
          audioPlayerService.currentUrl!,
        );
        if (success) {
          print('[Controller] ✅ 对讲已恢复');
        } else {
          print('[Controller] ❌ 对讲恢复失败');
          isTalking.value = false;
          talkStatus.value = '';
          // 恢复失败，禁用对讲模式
          await audioModeService.disableIntercomMode();
        }
      }
    } catch (e) {
      print('[Controller] ❌ 应用恢复处理异常: $e');
      Get.snackbar('错误', '恢复失败: $e');
    } finally {
      // 清除恢复标志和恢复状态
      _isResuming = false;
      isRecovering.value = false; // 恢复完成，清除恢复状态
    }
  }

  /// 处理应用进入后台
  void _handleAppPaused() {
    print('[Controller] 应用进入后台');
    // 标记不再是首次启动
    _isFirstLaunch = false;
    // 不停止推流，保持推流状态
    // 只记录当前状态，以便恢复时使用
    print('[Controller] 当前推流状态: ${isPushing.value}');
    print('[Controller] 当前对讲状态: ${isTalking.value}');
  }

  Future<void> _initializeServices() async {
    try {
      print('[Controller] 步骤1: 初始化基础服务...');
      // 初始化不需要权限的服务
      audioRecorderService = Get.put(AudioRecorderService());
      fileStorageService = Get.put(FileStorageService());
      webSocketService = Get.put(WebSocketService());
      sessionService = Get.put(EnforcementSessionService());
      uploadService = Get.put(FileUploadService());
      rtmpStreamingService = Get.put(RtmpStreamingService()); // 使用RTMP推流服务
      audioPlayerService = Get.put(AudioPlayerService()); // 音频播放服务
      audioModeService = Get.put(AudioModeService()); // 音频模式服务（回声消除）
      voiceService = Get.put(VoiceAnnouncementService()); // 语音播报服务

      // 等待音频播放器完全初始化（最多等待3秒）
      print('[Controller] 等待音频播放器初始化...');
      int waitCount = 0;
      while (!audioPlayerService.isInitialized.value && waitCount < 30) {
        await Future.delayed(const Duration(milliseconds: 100));
        waitCount++;
      }
      if (audioPlayerService.isInitialized.value) {
        print('[Controller] ✅ 音频播放器已就绪');
      } else {
        print('[Controller] ⚠️ 音频播放器初始化超时，但继续运行');
      }

      print('[Controller] ✅ 基础服务初始化完成');

      print('[Controller] 步骤2: 请求所有必需权限...');
      // 设置权限请求标志
      _isRequestingPermissions = true;

      // 请求所有权限，如果有任何一项被拒绝，则退出页面
      final allGranted = await permissionService
          .requestRealtimeEnforcementPermissions();

      if (!allGranted) {
        // 清除权限请求标志
        _isRequestingPermissions = false;

        print('[Controller] ❌ 权限未完全授予，准备返回首页');
        // 标记初始化失败
        isInitializationFailed.value = true;
        print('[Controller] 设置 isInitializationFailed = true');

        // 等待一下，让UI显示"正在返回..."
        await Future.delayed(const Duration(milliseconds: 200));

        // 返回首页
        print('[Controller] 调用 Get.back() 返回首页');
        Get.back();
        print('[Controller] Get.back() 已调用');

        return;
      }

      print('[Controller] ✅ 所有权限已授予');

      print('[Controller] 步骤3: 初始化RTMP推流服务（包含相机）...');
      // 权限授予后，初始化RTMP推流服务（会自动初始化相机）
      final rtmpInitialized = await rtmpStreamingService.initialize();

      // 相机初始化完成后，清除权限请求标志
      // 这样可以避免在最后一个权限对话框关闭时触发 _handleAppResumed()
      _isRequestingPermissions = false;

      if (rtmpInitialized) {
        isCameraInitialized.value = true;
        print('[Controller] ✅ RTMP推流服务初始化成功');
      } else {
        print('[Controller] ⚠️ RTMP推流服务初始化失败');
        Get.snackbar('错误', '相机初始化失败，请重试');
        await Future.delayed(const Duration(seconds: 1));
        Get.back();
        return;
      }

      print('[Controller] 步骤4: 启动GPS定位...');
      // 开始GPS定位（非阻塞）
      _startLocationTracking().catchError((e) {
        print('[Controller] ⚠️ GPS定位失败: $e');
      });
      print('[Controller] ✅ GPS定位已启动');

      print('[Controller] 步骤5: 启动时间更新...');
      // 更新时间
      _startTimeUpdate();
      print('[Controller] ✅ 时间更新启动完成');

      print('[Controller] 步骤6: 连接WebSocket...');
      // 连接WebSocket（非阻塞）
      _connectWebSocket();
      print('[Controller] ✅ WebSocket连接已启动');

      print('[Controller] 步骤7: 注册消息处理...');
      // 注册WebSocket消息处理
      _registerWebSocketHandlers();
      print('[Controller] ✅ 消息处理注册完成');

      print('[Controller] ========== 控制器初始化完成 ==========');
    } catch (e) {
      print('[Controller] ❌ 初始化过程出错: $e');
      Get.snackbar('初始化错误', '初始化失败: $e', duration: const Duration(seconds: 2));
      await Future.delayed(const Duration(seconds: 2));
      Get.back();
    }
  }

  Future<void> _startLocationTracking() async {
    try {
      print('[Controller] 开始获取GPS位置...');
      await locationService.getCurrentLocation().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('[Controller] ⏱️ GPS定位超时');
          throw Exception('GPS定位超时');
        },
      );

      print('[Controller] ✅ GPS位置获取成功');

      locationService.startWatch((location) {
        // 位置更新回调
        print(
          '[Controller] GPS位置更新: ${locationService.formatLocation(location)}',
        );
      });

      // 开始定时上报GPS
      _startGPSReport();
    } catch (e) {
      print('[Controller] ❌ GPS定位失败: $e');
      Get.snackbar(
        '提示',
        'GPS定位失败，位置信息将不可用',
        duration: const Duration(seconds: 3),
      );
    }
  }

  void _startGPSReport() {
    _gpsTimer?.cancel();
    _gpsTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (isConnected.value && locationService.currentLocation.value != null) {
        final loc = locationService.currentLocation.value!;
        webSocketService.sendGPS(
          loc.longitude,
          loc.latitude,
          altitude: loc.altitude,
          speed: loc.speed,
          direction: loc.direction,
        );
      }
    });
  }

  void _connectWebSocket() async {
    try {
      // 获取token
      final storage = await StorageService.getInstance();
      final token = storage.getAccessToken();

      if (token == null || token.isEmpty) {
        print('[Controller] Token不存在，跳过WebSocket连接');
        networkStatus.value = '未登录';
        return;
      }

      // 获取用户信息
      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.userId ?? 0;

      // 生成设备ID
      deviceId.value = '64010600131008${userId.toString().padLeft(5, '0')}M';

      // WebSocket地址
      const wsUrl = 'ws://192.168.2.14:8080/schedule/mobile';

      print('[Controller] 开始连接WebSocket');
      print('[Controller] 设备ID: ${deviceId.value}');
      print('[Controller] Token: ${token.substring(0, 20)}...');

      webSocketService.connect(wsUrl, token);

      // 监听连接状态
      ever(webSocketService.isConnected, (connected) {
        isConnected.value = connected;
        if (connected) {
          networkStatus.value = '已连接';
          networkColor.value = '#00FF00';
          print('[Controller] ✅ WebSocket已连接');
        } else {
          networkStatus.value = '未连接';
          networkColor.value = '#999999';
          print('[Controller] ❌ WebSocket未连接');
        }
      });
    } catch (e) {
      print('[Controller] WebSocket连接失败: $e');
      networkStatus.value = '连接失败';
    }
  }

  void _registerWebSocketHandlers() {
    // 监听WebSocket消息
    webSocketService.messageStream.listen((message) {
      final type = message['type'] as String?;
      print('[Controller] 收到WebSocket消息: $type');

      switch (type) {
        case 'START_PUSH':
          _handleStartPush(message);
          break;
        case 'STOP_PUSH':
          _handleStopPush();
          break;
        case 'START_TALK':
          _handleStartTalk(message);
          break;
        case 'STOP_TALK':
          _handleStopTalk();
          break;
        case 'TAKE_PHOTO':
          takePhoto();
          break;
        case 'START_RECORD':
          if (!isRecordingVideo.value) toggleVideoRecording();
          break;
        case 'STOP_RECORD':
          if (isRecordingVideo.value) toggleVideoRecording();
          break;
        default:
          print('[Controller] 未处理的消息类型: $type');
      }
    });
  }

  Future<void> _handleStartPush(Map<String, dynamic> message) async {
    // 防抖：如果正在处理推流，忽略重复调用
    if (_isHandlingStartPush) {
      print('[Controller] 正在处理推流启动，忽略重复调用');
      return;
    }

    _isHandlingStartPush = true;

    try {
      print('[Controller] ========== 收到推流指令 ==========');
      print('[Controller] 消息内容: $message');

      final data = message['data'] as Map<String, dynamic>?;
      if (data == null) {
        print('[Controller] ❌ 推流指令数据为空');
        Get.snackbar('错误', '推流指令格式错误');
        webSocketService.sendPushStatus('error', errMsg: '推流指令数据为空');
        return;
      }

      // 获取推流地址
      final urls = data['urls'] as Map<String, dynamic>?;
      if (urls == null) {
        print('[Controller] ❌ 推流地址为空');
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
        print('[Controller] ❌ 没有可用的推流地址');
        Get.snackbar('错误', '没有可用的推流地址');
        webSocketService.sendPushStatus('error', errMsg: '没有可用的推流地址');
        return;
      }

      print('[Controller] 选择推流协议: $protocol');
      print('[Controller] 推流地址: $selectedUrl');
      print('[Controller] 媒体服务器IP: ${data['mediaServerIp']}');
      print('[Controller] 媒体服务器端口: ${data['mediaServerPort']}');
      print('[Controller] 流ID: ${data['streamId']}');

      pushUrl.value = selectedUrl;
      isDispatched.value = true;

      if (protocol == 'RTMP') {
        // 使用RTMP推流
        print('[Controller] 准备RTMP推流...');

        // 不要重新初始化！直接使用已有的相机控制器
        if (rtmpStreamingService.controller == null) {
          print('[Controller] ❌ RTMP服务未初始化，无法推流');
          Get.snackbar('错误', '相机未初始化，请重新进入页面');
          webSocketService.sendPushStatus('error', errMsg: '相机未初始化');
          return;
        }

        print('[Controller] ✅ RTMP服务已就绪，开始推流');

        // 开始RTMP推流
        print('[Controller] 开始RTMP推流...');
        final success = await rtmpStreamingService.startStreaming(
          rtmpUrl: selectedUrl,
          width: 1920,
          height: 1080,
          fps: 60,
          videoBitrate: 1200, // kbps
          audioBitrate: 256, // kbps
        );

        print('[Controller] RTMP推流调用完成，结果: $success');

        if (success) {
          isPushing.value = true;
          networkStatus.value = '推流中';
          networkColor.value = '#FF0000';

          // 发送推流开始状态
          print('[Controller] 发送推流开始状态到服务器...');
          webSocketService.sendPushStatus('started');

          // 启动RTMP推流状态监控
          print('[Controller] 启动RTMP推流状态监控...');
          _startRtmpPushStatusMonitor();

          print('[Controller] ✅ RTMP推流已启动');
          ToastUtil.success('调度已开始');
        } else {
          print(
            '[Controller] ❌ RTMP推流启动失败: ${rtmpStreamingService.lastError.value}',
          );
          // 推流失败时，重置状态
          isPushing.value = false;
          isDispatched.value = false;
          pushUrl.value = '';
          networkStatus.value = '已连接';
          networkColor.value = '#00FF00';

          ToastUtil.error('调度启动失败');
          webSocketService.sendPushStatus(
            'error',
            errMsg: rtmpStreamingService.lastError.value,
          );
        }
      } else {
        // WebRTC推流（备选方案）
        print('[Controller] ⚠️ WebRTC推流暂不支持，请使用RTMP');
        ToastUtil.warning('暂不支持WebRTC推流');
        webSocketService.sendPushStatus('error', errMsg: 'WebRTC推流暂不支持');
      }
    } catch (e, stackTrace) {
      print('[Controller] ❌ 推流过程异常: $e');
      print('[Controller] 异常堆栈: $stackTrace');
      ToastUtil.error('推流异常');
      webSocketService.sendPushStatus('error', errMsg: e.toString());
    } finally {
      // 延迟重置标志
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStartPush = false;
      });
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
            '[Controller] 上报RTMP推流状态: 推流中, 时长: ${rtmpStreamingService.formatPushDuration}',
          );
        }
        webSocketService.sendPushStatus('pushing', errMsg: '推流正常');

        // 同时上报推流统计信息
        webSocketService.send('PUSH_STATS', {
          'duration': rtmpStreamingService.pushDuration.value,
          'url': rtmpStreamingService.currentUrl ?? '',
          'status': 'normal',
          'type': 'rtmp',
          'videoBitrate': rtmpStreamingService.videoBitrate.value,
          'audioBitrate': rtmpStreamingService.audioBitrate.value,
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

  void _handleStopPush() async {
    // 防抖：如果正在处理停止推流，忽略重复调用
    if (_isHandlingStopPush) {
      print('[Controller] 正在处理停止推流，忽略重复调用');
      return;
    }

    _isHandlingStopPush = true;

    try {
      print('[Controller] ========== 收到停止推流指令 ==========');

      // 停止推流状态监控
      _stopPushStatusMonitor();

      // 停止RTMP推流（强制停止，确保状态完全重置）
      print('[Controller] 停止RTMP推流...');
      try {
        await rtmpStreamingService.stopStreaming();
      } catch (e) {
        print('[Controller] ⚠️ 停止推流异常: $e');
      }

      // 确保推流状态完全重置
      isPushing.value = false;
      rtmpStreamingService.isPushing.value = false;

      isDispatched.value = false;
      pushUrl.value = '';
      networkStatus.value = '已连接';
      networkColor.value = '#00FF00';

      webSocketService.sendPushStatus('stopped');
      ToastUtil.info('调度已结束');

      print('[Controller] ✅ 停止推流完成');
    } finally {
      // 延迟重置标志
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStopPush = false;
      });
    }
  }

  void _handleStartTalk(Map<String, dynamic> message) async {
    // 防抖：如果正在处理对讲启动，忽略重复调用
    if (_isHandlingStartTalk) {
      print('[Controller] 正在处理对讲启动，忽略重复调用');
      return;
    }

    _isHandlingStartTalk = true;

    try {
      print('[Controller] ========== 收到对讲指令 ==========');
      print('[Controller] 完整消息 JSON:');
      print('[Controller] ${jsonEncode(message)}');
      print('[Controller] ==========================================');

      final data = message['data'] as Map<String, dynamic>?;
      if (data == null) {
        print('[Controller] ❌ 对讲指令数据为空');
        Get.snackbar('错误', '对讲指令格式错误');
        webSocketService.sendTalkStatus('error', errMsg: '对讲指令数据为空');
        return;
      }

      print('[Controller] data 字段内容:');
      print('[Controller] ${jsonEncode(data)}');
      print('[Controller] ==========================================');

      // 获取对讲地址
      final urls = data['urls'] as Map<String, dynamic>?;
      if (urls == null) {
        print('[Controller] ❌ 对讲地址为空');
        Get.snackbar('错误', '没有可用的对讲地址');
        webSocketService.sendTalkStatus('error', errMsg: '对讲地址为空');
        return;
      }

      print('[Controller] urls 字段完整内容:');
      print('[Controller] ${jsonEncode(urls)}');
      print('[Controller] ==========================================');

      print('[Controller] 对讲URLs: $urls');
      print('[Controller] URL对象的所有键: ${urls.keys.toList()}');

      // 打印每个字段的详细信息
      urls.forEach((key, value) {
        print('[Controller] urls[$key]: $value');
        if (value is Map) {
          print('[Controller] urls[$key] 的子字段: ${value.keys.toList()}');
        }
      });

      // ========== 选择拉流URL（接收PC音频）==========
      // 使用与 Uniapp 相同的优先级和字段名称
      String? selectedPullUrl;
      String pullProtocol = '';

      // 辅助函数：安全获取Map中的字符串值
      String? getMapUrl(dynamic data, String key) {
        if (data is Map) {
          final value = data[key];
          return value?.toString();
        }
        return null;
      }

      // 1. 优先 FLV (flv.url) - Uniapp 第一优先级
      final flvData = urls['flv'];
      if (flvData is Map) {
        final flvUrl = getMapUrl(flvData, 'url');
        if (flvUrl != null && flvUrl.isNotEmpty) {
          selectedPullUrl = flvUrl;
          pullProtocol = 'FLV (flv.url)';
          print('[Controller] ✅ 拉流选择 FLV (flv.url): $selectedPullUrl');
        }
      }

      // 2. FLV 字符串格式
      if (selectedPullUrl == null && flvData is String && flvData.isNotEmpty) {
        selectedPullUrl = flvData;
        pullProtocol = 'FLV (flv字符串)';
        print('[Controller] ✅ 拉流选择 FLV (flv字符串): $selectedPullUrl');
      }

      // 3. pull_flv - Uniapp 第二优先级
      if (selectedPullUrl == null && urls['pull_flv'] != null) {
        selectedPullUrl = urls['pull_flv'].toString();
        pullProtocol = 'FLV (pull_flv)';
        print('[Controller] ✅ 拉流选择 FLV (pull_flv): $selectedPullUrl');
      }

      // 4. rtmp.pull_url - Uniapp 第三优先级
      final rtmpData = urls['rtmp'];
      if (selectedPullUrl == null && rtmpData is Map) {
        final rtmpPullUrl = getMapUrl(rtmpData, 'pull_url');
        if (rtmpPullUrl != null && rtmpPullUrl.isNotEmpty) {
          selectedPullUrl = rtmpPullUrl;
          pullProtocol = 'RTMP (rtmp.pull_url)';
          print('[Controller] ✅ 拉流选择 RTMP (rtmp.pull_url): $selectedPullUrl');
        }
      }

      // 5. rtmp.url
      if (selectedPullUrl == null && rtmpData is Map) {
        final rtmpUrl = getMapUrl(rtmpData, 'url');
        if (rtmpUrl != null && rtmpUrl.isNotEmpty) {
          selectedPullUrl = rtmpUrl;
          pullProtocol = 'RTMP (rtmp.url)';
          print('[Controller] ✅ 拉流选择 RTMP (rtmp.url): $selectedPullUrl');
        }
      }

      // 6. pull_rtmp
      if (selectedPullUrl == null && urls['pull_rtmp'] != null) {
        selectedPullUrl = urls['pull_rtmp'].toString();
        pullProtocol = 'RTMP (pull_rtmp)';
        print('[Controller] ✅ 拉流选择 RTMP (pull_rtmp): $selectedPullUrl');
      }

      // 7. HLS (延迟较高，最后选择)
      final hlsData = urls['hls'];
      if (selectedPullUrl == null && hlsData is Map) {
        final hlsUrl = getMapUrl(hlsData, 'url');
        if (hlsUrl != null && hlsUrl.isNotEmpty) {
          selectedPullUrl = hlsUrl;
          pullProtocol = 'HLS (hls.url)';
          print('[Controller] ⚠️ 拉流选择 HLS (hls.url)（延迟较高）: $selectedPullUrl');
        }
      }

      if (selectedPullUrl == null && hlsData is String && hlsData.isNotEmpty) {
        selectedPullUrl = hlsData;
        pullProtocol = 'HLS (hls字符串)';
        print('[Controller] ⚠️ 拉流选择 HLS (hls字符串)（延迟较高）: $selectedPullUrl');
      }

      if (selectedPullUrl == null && urls['pull_hls'] != null) {
        selectedPullUrl = urls['pull_hls'].toString();
        pullProtocol = 'HLS (pull_hls)';
        print('[Controller] ⚠️ 拉流选择 HLS (pull_hls)（延迟较高）: $selectedPullUrl');
      }

      if (selectedPullUrl == null || selectedPullUrl.isEmpty) {
        print('[Controller] ❌ 没有可用的拉流地址');
        print(
          '[Controller] 已尝试的字段: flv.url, flv, pull_flv, rtmp.pull_url, rtmp.url, pull_rtmp, hls.url, hls, pull_hls',
        );
        print('[Controller] 实际收到的字段: ${urls.keys.toList()}');
        Get.snackbar('错误', '没有可用的对讲地址\n收到的字段: ${urls.keys.join(", ")}');
        webSocketService.sendTalkStatus('error', errMsg: '没有可用的拉流地址');
        return;
      }

      print('[Controller] ========================================');
      print('[Controller] 拉流协议: $pullProtocol');
      print('[Controller] 拉流URL: $selectedPullUrl');
      print('[Controller] ========================================');

      // 🔍 额外调试：测试 URL 是否可访问
      print('[Controller] 🔍 请手动测试此 URL 是否可以播放：');
      print('[Controller] 🔍 使用 VLC 或浏览器打开: $selectedPullUrl');
      print('[Controller] 🔍 如果 URL 无法播放，说明服务器端有问题');

      // 检查音频播放器是否已初始化（应该在服务启动时已初始化）
      if (!audioPlayerService.isInitialized.value) {
        print('[Controller] ⚠️ 音频播放器未初始化，尝试初始化...');

        // 尝试初始化（最多等待5秒）
        bool initialized = false;
        for (int i = 0; i < 50; i++) {
          await Future.delayed(const Duration(milliseconds: 100));
          if (audioPlayerService.isInitialized.value) {
            initialized = true;
            break;
          }
        }

        // 如果还是未初始化，手动调用初始化
        if (!initialized) {
          print('[Controller] 手动调用初始化...');
          initialized = await audioPlayerService.initialize();
        }

        if (!initialized) {
          print('[Controller] ❌ 音频播放器初始化失败');
          ToastUtil.error('音频播放器初始化失败');
          webSocketService.sendTalkStatus('error', errMsg: '音频播放器初始化失败');
          return;
        }

        print('[Controller] ✅ 音频播放器初始化成功');
      } else {
        print('[Controller] 播放器已初始化，跳过初始化步骤');
      }

      // 🎙️ 启用对讲模式（启用系统级AEC回声消除）
      print('[Controller] 🎙️ 启用对讲模式（AEC回声消除）...');
      await audioModeService.enableIntercomMode();

      // 开始播放音频流（接收调度中心的音频）
      print('[Controller] 开始播放音频流...');
      print('[Controller] ⏳ 等待 2 秒，让服务器创建流...');

      // 等待 2 秒，让服务器有时间创建流
      await Future.delayed(const Duration(seconds: 2));

      print('[Controller] 开始尝试播放...');

      final success = await audioPlayerService.startPlaying(selectedPullUrl);

      if (success) {
        isTalking.value = true;
        talkStatus.value = '对讲中';

        // 播放成功后设置音量
        await audioPlayerService.setVolume(1.0);
        print('[Controller] 音量已设置为最大');

        print('[Controller] ✅ 对讲已启动');
        print('[Controller] 发送对讲开始状态到服务器...');
        webSocketService.sendTalkStatus('started');

        ToastUtil.success('对讲已开始');
      } else {
        print('[Controller] ❌ 对讲启动失败: ${audioPlayerService.lastError.value}');

        // 对讲启动失败，禁用对讲模式
        await audioModeService.disableIntercomMode();

        ToastUtil.error('对讲启动失败');
        webSocketService.sendTalkStatus(
          'error',
          errMsg: audioPlayerService.lastError.value,
        );
      }
    } catch (e, stackTrace) {
      print('[Controller] ❌ 对讲过程异常: $e');
      print('[Controller] 异常堆栈: $stackTrace');
      ToastUtil.error('对讲异常');
      webSocketService.sendTalkStatus('error', errMsg: e.toString());
    } finally {
      // 延迟重置标志
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStartTalk = false;
      });
    }
  }

  void _handleStopTalk() async {
    // 防抖：如果正在处理停止对讲，忽略重复调用
    if (_isHandlingStopTalk) {
      print('[Controller] 正在处理停止对讲，忽略重复调用');
      return;
    }

    // 如果已经不在对讲状态，也忽略
    if (!isTalking.value) {
      print('[Controller] 已不在对讲状态，忽略停止对讲指令');
      return;
    }

    _isHandlingStopTalk = true;

    try {
      print('[Controller] ========== 收到停止对讲指令 ==========');

      // 停止音频播放
      if (audioPlayerService.isPlaying.value) {
        print('[Controller] 停止音频播放...');
        await audioPlayerService.stopPlaying();
      }

      isTalking.value = false;
      talkStatus.value = '';

      // 🎙️ 禁用对讲模式（恢复正常音频模式）
      print('[Controller] 🎙️ 禁用对讲模式...');
      await audioModeService.disableIntercomMode();

      // 发送对讲停止状态
      webSocketService.sendTalkStatus('stopped');

      // 使用 ToastUtil 而不是直接使用 Get.snackbar
      ToastUtil.info('对讲已结束');
    } finally {
      // 延迟重置标志，避免服务器快速发送的重复消息
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStopTalk = false;
      });
    }
  }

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

  /// 切换摄像头
  Future<void> toggleCamera() async {
    try {
      print('[Controller] ========== 切换摄像头 ==========');

      // 切换相机方向
      cameraPosition.value = cameraPosition.value == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      // 使用RTMP服务切换摄像头
      await rtmpStreamingService.switchCamera();

      print('[Controller] ✅ 摄像头切换完成');
      ToastUtil.success('已切换摄像头');
    } catch (e) {
      print('[Controller] ❌ 切换摄像头失败: $e');
      ToastUtil.error('切换摄像头失败');
    }
  }

  /// 拍照
  Future<void> takePhoto() async {
    try {
      print('[Controller] ========== 开始拍照 ==========');

      if (cameraController == null) {
        print('[Controller] ❌ 相机控制器为空');
        Get.snackbar('提示', '相机未初始化');
        return;
      }

      if (!isCameraInitialized.value) {
        print('[Controller] ❌ 相机未初始化');
        Get.snackbar('提示', '相机未初始化');
        return;
      }

      if (!(cameraController!.value.isInitialized ?? false)) {
        print('[Controller] ❌ 相机未就绪');
        Get.snackbar('提示', '相机未就绪');
        return;
      }

      print('[Controller] 相机状态检查通过，开始拍照...');

      // 生成文件路径
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'photo_$timestamp.jpg';
      final tempPath = await fileStorageService.getTempFilePath(fileName);

      // 使用rtmp_streaming的拍照功能
      final savedPath = await rtmpStreamingService.takeSnapshot(tempPath);

      if (savedPath == null) {
        print('[Controller] ❌ 拍照失败');
        Get.snackbar('错误', '拍照失败');
        return;
      }

      print('[Controller] 拍照完成，图片路径: $savedPath');

      // 保存文件
      final finalPath = await fileStorageService.saveFile(
        savedPath,
        fileName,
        FileType.photo,
      );

      // 获取文件大小
      final fileSize = await fileStorageService.getFileSize(finalPath);

      // 创建文件记录
      final file = EnforcementFile(
        id: 'photo_$timestamp',
        type: FileType.photo,
        filePath: finalPath,
        fileName: fileName,
        fileSize: fileSize,
        createTime: DateTime.now(),
        location: locationService.currentLocation.value,
        deviceId: deviceId.value,
        uploaded: false,
      );

      // 保存记录
      await fileStorageService.saveEnforcementFile(file);

      // 添加到会话
      sessionService.addFileToSession(file);

      print('[Controller] ✅ 拍照成功: $fileName');

      // 语音播报
      voiceService.announce(Announcements.photoTaken);
    } catch (e, stackTrace) {
      print('[Controller] ❌ 拍照失败: $e');
      print('[Controller] 堆栈: $stackTrace');
      ToastUtil.error('拍照失败');
    }
  }

  /// 开始/停止录像
  Future<void> toggleVideoRecording() async {
    try {
      print('[Controller] ========== 录像操作 ==========');

      if (cameraController == null) {
        print('[Controller] ❌ 相机控制器为空');
        Get.snackbar('提示', '相机未初始化');
        return;
      }

      if (!isCameraInitialized.value) {
        print('[Controller] ❌ 相机未初始化');
        Get.snackbar('提示', '相机未初始化');
        return;
      }

      if (!(cameraController!.value.isInitialized ?? false)) {
        print('[Controller] ❌ 相机未就绪');
        Get.snackbar('提示', '相机未就绪');
        return;
      }

      if (isRecordingVideo.value) {
        print('[Controller] ========== 停止录像 ==========');

        // 停止计时器
        _videoRecordTimer?.cancel();
        _videoRecordTimer = null;
        final recordedDuration = videoRecordDuration.value;
        videoRecordDuration.value = 0;

        await cameraController!.stopVideoRecording();
        isRecordingVideo.value = false;

        print('[Controller] ✅ 录像已停止');

        // 保存视频文件到执法记录目录
        if (_currentVideoPath != null) {
          try {
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            final fileName = 'video_$timestamp.mp4';

            // 保存文件
            final savedPath = await fileStorageService.saveFile(
              _currentVideoPath!,
              fileName,
              FileType.video,
            );

            // 获取文件大小
            final fileSize = await fileStorageService.getFileSize(savedPath);

            // 创建文件记录
            final file = EnforcementFile(
              id: 'video_$timestamp',
              type: FileType.video,
              filePath: savedPath,
              fileName: fileName,
              fileSize: fileSize,
              duration: recordedDuration,
              createTime: DateTime.now(),
              location: locationService.currentLocation.value,
              deviceId: deviceId.value,
              uploaded: false,
            );

            // 保存记录
            await fileStorageService.saveEnforcementFile(file);

            // 添加到会话
            sessionService.addFileToSession(file);

            print('[Controller] ✅ 视频文件已保存到执法记录');
          } catch (e) {
            print('[Controller] ❌ 保存视频文件失败: $e');
            ToastUtil.error('保存视频失败: $e');
            return;
          } finally {
            _currentVideoPath = null;
          }
        }

        // 语音播报
        voiceService.announce(Announcements.videoStop);
      } else {
        print('[Controller] ========== 开始录像 ==========');

        // 生成文件路径
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'video_$timestamp.mp4';
        final videoPath = await fileStorageService.getTempFilePath(fileName);
        _currentVideoPath = videoPath;

        await cameraController!.startVideoRecording(videoPath);
        isRecordingVideo.value = true;

        // 启动计时器
        videoRecordDuration.value = 0;
        _videoRecordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          videoRecordDuration.value++;
        });

        print('[Controller] ✅ 录像已开始');

        // 语音播报
        voiceService.announce(Announcements.videoStart);
      }
    } catch (e, stackTrace) {
      print('[Controller] ❌ 录像操作失败: $e');
      print('[Controller] 堆栈: $stackTrace');
      ToastUtil.error('录像操作失败');
      isRecordingVideo.value = false;
    }
  }

  /// 开始/停止录音
  Future<void> toggleAudioRecording() async {
    try {
      if (isRecordingAudio.value) {
        print('[Controller] ========== 停止录音 ==========');

        // 停止录音
        final audioPath = await audioRecorderService.stopRecording();
        isRecordingAudio.value = false;

        if (audioPath != null) {
          // 生成文件名
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final fileName = 'audio_$timestamp.m4a';

          // 保存文件
          final savedPath = await fileStorageService.saveFile(
            audioPath,
            fileName,
            FileType.audio,
          );

          // 获取文件大小
          final fileSize = await fileStorageService.getFileSize(savedPath);

          // 创建文件记录
          final file = EnforcementFile(
            id: 'audio_$timestamp',
            type: FileType.audio,
            filePath: savedPath,
            fileName: fileName,
            fileSize: fileSize,
            duration: audioRecorderService.recordDuration.value,
            createTime: DateTime.now(),
            location: locationService.currentLocation.value,
            deviceId: deviceId.value,
            uploaded: false,
          );

          // 保存记录
          await fileStorageService.saveEnforcementFile(file);

          // 添加到会话
          sessionService.addFileToSession(file);

          print('[Controller] ✅ 录音成功');

          // 语音播报
          voiceService.announce(Announcements.audioStop);
        }
      } else {
        print('[Controller] ========== 开始录音 ==========');

        // 开始录音
        await audioRecorderService.startRecording();
        isRecordingAudio.value = true;

        // 语音播报
        voiceService.announce(Announcements.audioStart);
      }
    } catch (e) {
      print('[Controller] ❌ 录音操作失败: $e');
      ToastUtil.error('录音操作失败');
      isRecordingAudio.value = false;
    }
  }

  /// 上传所有未上传的文件
  Future<void> uploadAllFiles() async {
    try {
      ToastUtil.info('开始上传文件...');

      final files = fileStorageService.getAllFiles();
      final result = await uploadService.batchUploadFiles(files);

      final success = result['success'] as int;
      final failed = result['failed'] as int;

      if (failed == 0) {
        ToastUtil.success('文件上传成功');
      } else {
        ToastUtil.warning('部分文件上传失败');
      }
    } catch (e) {
      print('[Controller] 上传文件失败: $e');
      ToastUtil.error('文件上传失败');
    }
  }

  /// 获取录音时长
  String get audioFormatDuration => audioRecorderService.formatDuration;

  /// 获取录像时长
  String get videoFormatDuration {
    final minutes = videoRecordDuration.value ~/ 60;
    final seconds = videoRecordDuration.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// 获取会话文件数量
  int get sessionFileCount => sessionService.fileCount;

  /// 获取会话时长
  String get sessionDuration => sessionService.formatSessionDuration;

  /// 清理资源
  void _cleanup() {
    print('[Controller] ========== 清理资源 ==========');

    // 取消防抖定时器
    _cancelResumeDebounce();

    // 恢复竖屏模式
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // 停止推流状态监控
    _stopPushStatusMonitor();

    // 停止RTMP推流
    if (isPushing.value && rtmpStreamingService.isPushing.value) {
      rtmpStreamingService.stopStreaming();
    }

    // 释放RTMP资源
    rtmpStreamingService.dispose();

    // 停止对讲
    if (isTalking.value && audioPlayerService.isPlaying.value) {
      audioPlayerService.stopPlaying();
    }

    // 禁用对讲模式（恢复正常音频模式）
    if (isTalking.value) {
      audioModeService.disableIntercomMode();
    }

    // 注意：不释放音频播放器资源，因为它是全局服务
    // audioPlayerService.dispose(); // 移除这行，避免影响其他页面

    // 停止录音
    if (isRecordingAudio.value) {
      audioRecorderService.stopRecording();
    }

    // 停止录像
    if (isRecordingVideo.value) {
      cameraController?.stopVideoRecording();
    }

    // 取消录像计时器
    _videoRecordTimer?.cancel();

    // 释放相机
    cameraController?.dispose();

    // 停止GPS
    locationService.stopWatch();
    _gpsTimer?.cancel();

    // 断开WebSocket
    webSocketService.disconnect();

    print('[Controller] ✅ 资源清理完成');
  }
}
