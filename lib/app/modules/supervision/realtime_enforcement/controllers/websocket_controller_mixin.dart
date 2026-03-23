import 'dart:async';
import 'package:get/get.dart';
import '../../../../services/location_service.dart';
import '../../../../services/websocket_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../controllers/auth_controller.dart';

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
        print('[WebSocketMixin] 检测到已有连接，先断开...');
        webSocketService.disconnect();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // 获取token
      final storage = await StorageService.getInstance();
      final token = storage.getAccessToken();

      if (token == null || token.isEmpty) {
        print('[WebSocketMixin] Token不存在，跳过WebSocket连接');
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

      print('[WebSocketMixin] 开始连接WebSocket');
      print('[WebSocketMixin] 设备ID: ${deviceId.value}');
      print('[WebSocketMixin] Token: ${token.substring(0, 20)}...');

      webSocketService.connect(wsUrl, token);

      // 监听连接状态
      ever(webSocketService.isConnected, (connected) {
        isConnected.value = connected;
        if (connected) {
          networkStatus.value = '已连接';
          networkColor.value = '#00FF00';
          print('[WebSocketMixin] ✅ WebSocket已连接');
        } else {
          networkStatus.value = '未连接';
          networkColor.value = '#999999';
          print('[WebSocketMixin] ❌ WebSocket未连接');
        }
      });
    } catch (e) {
      print('[WebSocketMixin] WebSocket连接失败: $e');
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
      print('[WebSocketMixin] 收到WebSocket消息: $type');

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
          print('[WebSocketMixin] 未处理的消息类型: $type');
      }
    });
  }

  /// 启动GPS定位追踪
  Future<void> startLocationTracking() async {
    try {
      print('[WebSocketMixin] 开始获取GPS位置...');
      await locationService.getCurrentLocation().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('[WebSocketMixin] ⏱️ GPS定位超时');
          throw Exception('GPS定位超时');
        },
      );

      print('[WebSocketMixin] ✅ GPS位置获取成功');

      locationService.startWatch((location) {
        // 位置更新回调
        print(
          '[WebSocketMixin] GPS位置更新: ${locationService.formatLocation(location)}',
        );
      });

      // 开始定时上报GPS
      _startGPSReport();
    } catch (e) {
      print('[WebSocketMixin] ❌ GPS定位失败: $e');
      Get.snackbar(
        '提示',
        'GPS定位失败，位置信息将不可用',
        duration: const Duration(seconds: 3),
      );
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
    print('[WebSocketMixin] 清理WebSocket资源...');

    // 停止GPS
    locationService.stopWatch();
    _gpsTimer?.cancel();

    // 断开WebSocket
    webSocketService.disconnect();

    print('[WebSocketMixin] ✅ WebSocket已断开');
  }
}
