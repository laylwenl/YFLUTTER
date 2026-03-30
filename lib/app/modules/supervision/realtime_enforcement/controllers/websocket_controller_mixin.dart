import 'dart:async';

import 'package:get/get.dart';

import '../../../../controllers/auth_controller.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../services/location_service.dart';
import '../../../../services/websocket_service.dart';
import '../../../../core/utils/toast_util.dart';

/// WebSocket通信 Mixin
/// 负责：WebSocket连接管理、消息接收和分发、GPS定时上报、状态上报
mixin WebSocketControllerMixin on GetxController {
  // 需要子类提供的服务
  LocationService get locationService;
  WebSocketService get webSocketService;

  // WebSocket状态
  final isConnected = false.obs;
  final deviceId = ''.obs;
  final networkStatus = '未连接'.obs;
  final networkColor = RxString('#999999');

  // GPS定时上报
  Timer? _gpsTimer;

  /// 连接WebSocket
  Future<void> connectWebSocket() async {
    try {
      // 如果已经连接，先断开
      if (webSocketService.isConnected.value) {
        webSocketService.disconnect();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // 获取token
      final storage = await StorageService.getInstance();
      final token = storage.getAccessToken();

      if (token == null || token.isEmpty) {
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

      webSocketService.connect(wsUrl, token);

      // 监听连接状态
      ever(webSocketService.isConnected, (connected) {
        isConnected.value = connected;
        if (connected) {
          networkStatus.value = '已连接';
          networkColor.value = '#00FF00';
        } else {
          networkStatus.value = '未连接';
          networkColor.value = '#999999';
          AppLogger.e('WebSocket未连接');
        }
      });
    } catch (e, stackTrace) {
      AppLogger.e('WebSocket连接失败: $e', error: e, stackTrace: stackTrace);
      networkStatus.value = '连接失败';
    }
  }

  /// 注册WebSocket消息处理器
  /// 需要子类实现具体的消息处理逻辑
  void registerWebSocketHandlers({
    required Function(Map<String, dynamic>) onStartPush,
    required Function() onStopPush,
    required Function(Map<String, dynamic>) onStartTalk,
    required Function() onStopTalk,
    required Function() onTakePhoto,
    required Function() onStartRecord,
    required Function() onStopRecord,
  }) {
    // 监听WebSocket消息
    webSocketService.messageStream.listen((message) {
      final type = message['type'] as String?;

      switch (type) {
        case 'START_PUSH':
          onStartPush(message);
          break;
        case 'STOP_PUSH':
          onStopPush();
          break;
        case 'START_TALK':
          onStartTalk(message);
          break;
        case 'STOP_TALK':
          onStopTalk();
          break;
        case 'TAKE_PHOTO':
          onTakePhoto();
          break;
        case 'START_RECORD':
          onStartRecord();
          break;
        case 'STOP_RECORD':
          onStopRecord();
          break;
        default:
      }
    });
  }

  /// 启动GPS定位追踪
  Future<void> startLocationTracking() async {
    try {
      await locationService.getCurrentLocation().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('GPS定位超时');
        },
      );

      locationService.startWatch((location) {
        // 位置更新回调
      });

      // 开始定时上报GPS
      _startGPSReport();
    } catch (e, stackTrace) {
      AppLogger.e('GPS定位失败', error: e, stackTrace: stackTrace);
      ToastUtil.warning('GPS定位失败，位置信息将不可用', duration: const Duration(seconds: 3));
    }
  }

  /// 开始GPS定时上报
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

  /// 清理WebSocket资源
  void disposeWebSocket() {
    // 停止GPS
    locationService.stopWatch();
    _gpsTimer?.cancel();

    // 断开WebSocket
    webSocketService.disconnect();
  }
}
