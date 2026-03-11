import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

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

  /// 连接WebSocket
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
      print('[WebSocket] 连接到: $uri');
      
      _channel = WebSocketChannel.connect(uri);
      
      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message as String) as Map<String, dynamic>;
            print('[WebSocket] 收到消息: ${data['type']}');
            _messageController.add(data);
          } catch (e) {
            print('[WebSocket] 消息解析失败: $e');
          }
        },
        onError: (error) {
          print('[WebSocket] 错误: $error');
          lastError.value = error.toString();
          _handleDisconnect();
        },
        onDone: () {
          print('[WebSocket] 连接关闭');
          _handleDisconnect();
        },
      );
      
      isConnected.value = true;
      lastError.value = '';
      _reconnectAttempts = 0;
      
      // 立即发送一次心跳作为注册确认
      Future.delayed(const Duration(milliseconds: 100), () {
        if (isConnected.value) {
          send('HEARTBEAT', {
            'battery': 100,
            'signal': 4,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
          });
          print('[WebSocket] 发送初始心跳');
        }
      });
      
      _startHeartbeat();
      
      print('[WebSocket] 连接成功');
    } catch (e) {
      print('[WebSocket] 连接失败: $e');
      lastError.value = e.toString();
      _scheduleReconnect();
    }
  }

  /// 处理断开连接
  void _handleDisconnect() {
    isConnected.value = false;
    _stopHeartbeat();
    _scheduleReconnect();
  }

  /// 计划重连
  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      print('[WebSocket] 达到最大重连次数');
      return;
    }
    
    _reconnectAttempts++;
    final delay = Duration(seconds: (1 << (_reconnectAttempts - 1)).clamp(1, 30));
    
    print('[WebSocket] 将在 ${delay.inSeconds} 秒后重连 (第$_reconnectAttempts次)');
    
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      print('[WebSocket] 开始重连...');
      _connect();
    });
  }

  /// 发送消息
  void send(String type, Map<String, dynamic> data) {
    if (_channel == null || !isConnected.value) {
      print('[WebSocket] 未连接，无法发送消息');
      return;
    }
    
    try {
      final message = {'type': type, ...data};
      _channel!.sink.add(jsonEncode(message));
      print('[WebSocket] 发送消息: $type');
    } catch (e) {
      print('[WebSocket] 发送消息失败: $e');
    }
  }

  /// 启动心跳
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

  /// 停止心跳
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// 发送GPS位置
  void sendGPS(double longitude, double latitude, {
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

  /// 发送推流状态
  void sendPushStatus(String status, {String? errMsg}) {
    send('PUSH_STATUS', {
      'status': status,
      'errMsg': errMsg,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// 发送对讲状态
  void sendTalkStatus(String status, {String? errMsg}) {
    send('TALK_STATUS', {
      'status': status,
      'errMsg': errMsg,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// 发送SOS报警
  void sendSOS(String reason, {
    double? longitude,
    double? latitude,
  }) {
    send('SOS', {
      'reason': reason,
      'location': {
        'longitude': longitude ?? 0,
        'latitude': latitude ?? 0,
      },
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// 断开连接
  void disconnect() {
    print('[WebSocket] 主动断开连接');
    
    _stopHeartbeat();
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = _maxReconnectAttempts; // 阻止自动重连
    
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
