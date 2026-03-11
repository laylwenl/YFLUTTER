import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as webrtc;
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// WebRTC推流服务
class WebRTCStreamingService extends GetxService {
  webrtc.RTCPeerConnection? _peerConnection;
  webrtc.MediaStream? _localStream;

  final isPushing = false.obs;
  final pushStatus = ''.obs;
  final lastError = ''.obs;

  // 推流统计
  final pushDuration = 0.obs;
  Timer? _pushTimer;
  String? _currentUrl;

  late final Dio dio;

  WebRTCStreamingService() {
    // 创建Dio实例并配置
    dio = Dio();

    // 禁用HTTPS证书验证（仅用于开发环境）
    (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };
  }

  /// 初始化WebRTC
  Future<bool> initialize() async {
    try {
      print('[WebRTC] 初始化WebRTC...');

      // 获取本地媒体流（相机+麦克风）
      final Map<String, dynamic> mediaConstraints = {
        'audio': true,
        'video': {
          'mandatory': {
            'minWidth': '1280',
            'minHeight': '720',
            'minFrameRate': '25',
          },
          'facingMode': 'environment', // 后置摄像头
          'optional': [],
        },
      };

      _localStream = await webrtc.navigator.mediaDevices.getUserMedia(
        mediaConstraints,
      );

      print('[WebRTC] ✅ 本地媒体流获取成功');
      return true;
    } catch (e) {
      print('[WebRTC] ❌ 初始化失败: $e');
      lastError.value = e.toString();
      return false;
    }
  }

  /// 开始推流
  Future<bool> startStreaming({required String webrtcUrl}) async {
    try {
      if (_localStream == null) {
        print('[WebRTC] ❌ 本地媒体流未初始化');
        lastError.value = '本地媒体流未初始化';
        return false;
      }

      print('[WebRTC] ========== 开始WebRTC推流 ==========');
      print('[WebRTC] URL: $webrtcUrl');

      _currentUrl = webrtcUrl;
      pushStatus.value = '正在连接...';

      // 创建PeerConnection
      final Map<String, dynamic> configuration = {
        'iceServers': [
          {'urls': 'stun:stun.l.google.com:19302'},
        ],
        'sdpSemantics': 'unified-plan',
      };

      final Map<String, dynamic> offerSdpConstraints = {
        'mandatory': {
          'OfferToReceiveAudio': false,
          'OfferToReceiveVideo': false,
        },
        'optional': [],
      };

      _peerConnection = await webrtc.createPeerConnection(configuration);

      // 添加本地流到PeerConnection
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      print('[WebRTC] 创建Offer...');

      // 创建Offer
      webrtc.RTCSessionDescription offer = await _peerConnection!.createOffer(
        offerSdpConstraints,
      );
      await _peerConnection!.setLocalDescription(offer);

      print('[WebRTC] Offer创建成功，等待ICE gathering完成...');

      // 等待ICE gathering完成
      await _waitForIceGatheringComplete();

      // 获取完整的SDP（包含ICE candidates）
      final completeOffer = await _peerConnection!.getLocalDescription();
      if (completeOffer == null || completeOffer.sdp == null) {
        throw Exception('无法获取完整的Offer SDP');
      }

      print('[WebRTC] ICE gathering完成');
      print('[WebRTC] SDP类型: ${completeOffer.type}');
      print(
        '[WebRTC] SDP前200字符: ${completeOffer.sdp!.substring(0, completeOffer.sdp!.length > 200 ? 200 : completeOffer.sdp!.length)}',
      );

      // 发送Offer到服务器
      print('[WebRTC] 发送Offer到服务器...');

      final response = await dio.post(
        webrtcUrl,
        data: completeOffer.sdp, // 发送完整的SDP（包含ICE candidates）
        options: Options(
          headers: {
            'Content-Type': 'text/plain;charset=utf-8', // ZLMediaKit要求的格式
          },
          validateStatus: (status) => status! < 500,
          responseType: ResponseType.json, // 期望返回JSON
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('服务器返回错误: ${response.statusCode} - ${response.data}');
      }

      print('[WebRTC] 服务器响应状态: ${response.statusCode}');
      print('[WebRTC] 响应数据类型: ${response.data.runtimeType}');

      // ZLMediaKit返回JSON格式: {"code": 0, "id": "xxx", "sdp": "v=0..."}
      String? answerSdp;

      if (response.data is Map) {
        final answerData = response.data as Map<String, dynamic>;

        print(
          '[WebRTC] JSON响应: code=${answerData['code']}, id=${answerData['id']}',
        );

        // 检查是否有错误
        if (answerData['code'] != null && answerData['code'] != 0) {
          throw Exception(
            '服务器返回错误: ${answerData['msg'] ?? answerData['code']}',
          );
        }

        // 从JSON中提取SDP
        answerSdp = answerData['sdp'] as String?;

        if (answerSdp != null) {
          print('[WebRTC] 从JSON提取SDP成功，长度: ${answerSdp.length}');
          print(
            '[WebRTC] Answer SDP前200字符: ${answerSdp.substring(0, answerSdp.length > 200 ? 200 : answerSdp.length)}',
          );
        }
      } else if (response.data is String) {
        // 如果是纯文本，尝试解析为JSON
        try {
          final jsonData = json.decode(response.data as String);
          if (jsonData is Map) {
            answerSdp = jsonData['sdp'] as String?;
            print('[WebRTC] 从字符串解析JSON并提取SDP');
          }
        } catch (e) {
          // 如果不是JSON，就当作纯SDP
          answerSdp = response.data as String;
          print('[WebRTC] 收到纯文本SDP');
        }
      }

      if (answerSdp == null || answerSdp.isEmpty) {
        throw Exception('服务器未返回Answer SDP');
      }

      // 去除可能的空白字符
      answerSdp = answerSdp.trim();

      print('[WebRTC] 准备设置远程描述，SDP长度: ${answerSdp.length}');

      // 设置远程描述
      await _peerConnection!.setRemoteDescription(
        webrtc.RTCSessionDescription(answerSdp, 'answer'),
      );

      print('[WebRTC] ✅ WebRTC连接建立成功');

      isPushing.value = true;
      pushStatus.value = '推流中';
      pushDuration.value = 0;

      // 启动推流计时器
      _startPushTimer();

      print('[WebRTC] ✅ 推流已启动');

      return true;
    } catch (e) {
      print('[WebRTC] ❌ 推流启动失败: $e');
      lastError.value = e.toString();
      pushStatus.value = '推流失败';
      isPushing.value = false;

      // 清理资源
      await _cleanup();

      return false;
    }
  }

  /// 停止推流
  Future<bool> stopStreaming() async {
    try {
      print('[WebRTC] ========== 停止推流 ==========');
      print('[WebRTC] 总推流时长: $formatPushDuration');

      await _cleanup();

      _stopPushTimer();
      isPushing.value = false;
      pushStatus.value = '';
      pushDuration.value = 0;
      _currentUrl = null;

      print('[WebRTC] ✅ 推流停止成功');

      return true;
    } catch (e) {
      print('[WebRTC] ❌ 推流停止失败: $e');
      lastError.value = e.toString();
      return false;
    }
  }

  /// 清理资源
  Future<void> _cleanup() async {
    try {
      await _peerConnection?.close();
      _peerConnection = null;
    } catch (e) {
      print('[WebRTC] 清理PeerConnection失败: $e');
    }
  }

  /// 等待ICE gathering完成
  Future<void> _waitForIceGatheringComplete() async {
    if (_peerConnection == null) return;

    final completer = Completer<void>();
    Timer? timeoutTimer;

    // 设置超时（10秒）
    timeoutTimer = Timer(const Duration(seconds: 10), () {
      if (!completer.isCompleted) {
        print('[WebRTC] ⚠️ ICE gathering超时，继续推流');
        completer.complete();
      }
    });

    // 监听ICE gathering状态
    _peerConnection!.onIceGatheringState = (state) {
      print('[WebRTC] ICE gathering状态: $state');
      if (state == webrtc.RTCIceGatheringState.RTCIceGatheringStateComplete) {
        timeoutTimer?.cancel();
        if (!completer.isCompleted) {
          completer.complete();
        }
      }
    };

    await completer.future;
  }

  /// 启动推流计时器
  void _startPushTimer() {
    _stopPushTimer();
    _pushTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isPushing.value) {
        pushDuration.value++;

        // 每10秒输出一次推流状态
        if (pushDuration.value % 10 == 0) {
          print('[WebRTC] 推流中... 已推流 ${pushDuration.value} 秒');
          print('[WebRTC] 推流地址: $_currentUrl');

          // 检查连接状态
          final connectionState = _peerConnection?.connectionState;
          print('[WebRTC] 连接状态: $connectionState');

          if (connectionState ==
                  webrtc.RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
              connectionState ==
                  webrtc.RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
            print('[WebRTC] ⚠️ 检测到连接断开，自动停止');
            stopStreaming();
          }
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

  /// 获取本地视频渲染器
  webrtc.RTCVideoRenderer? getLocalRenderer() {
    if (_localStream == null) return null;

    final renderer = webrtc.RTCVideoRenderer();
    renderer.initialize().then((_) {
      renderer.srcObject = _localStream;
    });

    return renderer;
  }

  /// 释放资源
  Future<void> dispose() async {
    if (isPushing.value) {
      await stopStreaming();
    }

    _stopPushTimer();

    // 释放本地流
    _localStream?.getTracks().forEach((track) {
      track.stop();
    });
    await _localStream?.dispose();
    _localStream = null;
  }

  @override
  void onClose() {
    dispose();
    super.onClose();
  }
}
