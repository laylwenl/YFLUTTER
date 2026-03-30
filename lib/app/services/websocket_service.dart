import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/utils/app_logger.dart';

/// WebSocket服务
class WebSocketService extends GetxService {
  WebSocketChannel? _channel;
  final isConnected = false.obs;
  final deviceId = ''.obs;
  final lastError = ''.obs;

  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;

  String? _wsUrl;
  String? _token;

  void connect(String url, String token) {
    _wsUrl = url;
    _token = token;
    _connect();
  }

  void _connect() {
    try {
      if (_wsUrl == null || _token == null) {
        throw Exception('WebSocket URL或Token未设置');
      }

      final uri = Uri.parse('$_wsUrl?token=${Uri.encodeComponent(_token!)}');
      _channel = WebSocketChannel.connect(uri);

      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message as String) as Map<String, dynamic>;
            _messageController.add(data);
          } catch (e, stackTrace) {
            AppLogger.e('WebSocket消息解析失败', error: e, stackTrace: stackTrace);
          }
        },
        onError: (error) {
          AppLogger.e('WebSocket错误', error: error);
          lastError.value = error.toString();
          _handleDisconnect();
        },
        onDone: () {
          _handleDisconnect();
        },
      );

      isConnected.value = true;
      lastError.value = '';
      _reconnectAttempts = 0;

      Future.delayed(const Duration(milliseconds: 100), () {
        if (isConnected.value) {
          send('HEARTBEAT', {
            'battery': 100,
            'signal': 4,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
          });
        }
      });

      _startHeartbeat();
    } catch (e, stackTrace) {
      AppLogger.e('WebSocket连接失败', error: e, stackTrace: stackTrace);
      lastError.value = e.toString();
      _scheduleReconnect();
    }
  }

  void _handleDisconnect() {
    isConnected.value = false;
    _stopHeartbeat();
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      AppLogger.w('WebSocket达到最大重连次数');
      return;
    }

    _reconnectAttempts++;
    final delay = Duration(
      seconds: (1 << (_reconnectAttempts - 1)).clamp(1, 30),
    );

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      _connect();
    });
  }

  void send(String type, Map<String, dynamic> data) {
    if (_channel == null || !isConnected.value) return;

    try {
      final message = {'type': type, ...data};
      _channel!.sink.add(jsonEncode(message));
    } catch (e, stackTrace) {
      AppLogger.e('WebSocket发送消息失败', error: e, stackTrace: stackTrace);
    }
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (isConnected.value) {
        send('HEARTBEAT', {
          'battery': 100,
          'signal': 4,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void sendGPS(
    double longitude,
    double latitude, {
    double? altitude,
    double? speed,
    double? direction,
  }) {
    send('GPS', {
      'longitude': longitude,
      'latitude': latitude,
      'altitude': altitude ?? 0,
      'speed': speed ?? 0,
      'direction': direction ?? 0,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void sendPushStatus(String status, {String? errMsg}) {
    send('PUSH_STATUS', {
      'status': status,
      'errMsg': errMsg,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void sendTalkStatus(String status, {String? errMsg}) {
    send('TALK_STATUS', {
      'status': status,
      'errMsg': errMsg,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void sendSOS(String reason, {double? longitude, double? latitude}) {
    send('SOS', {
      'reason': reason,
      'location': {'longitude': longitude ?? 0, 'latitude': latitude ?? 0},
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void disconnect() {
    _stopHeartbeat();
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = _maxReconnectAttempts;
    _channel?.sink.close();
    _channel = null;
    isConnected.value = false;
  }

  @override
  void onClose() {
    disconnect();
    _messageController.close();
    super.onClose();
  }
}
