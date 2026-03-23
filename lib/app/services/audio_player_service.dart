import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:audio_session/audio_session.dart' as audio_session;

/// 音频播放服务（用于对讲接收）
/// 使用原生 ExoPlayer 播放实时音频流（RTMP/FLV/HLS）
class AudioPlayerService extends GetxService {
  static const MethodChannel _channel = MethodChannel(
    'com.nxjwxx.food_app/audio_player',
  );

  final isPlaying = false.obs;
  final playStatus = ''.obs;
  final lastError = ''.obs;
  final isInitialized = false.obs;

  String? _currentUrl;

  @override
  void onInit() {
    super.onInit();
    // 服务创建时立即初始化，避免第一次播放失败
    _preInitialize();
  }

  /// 预初始化（在服务启动时执行）
  Future<void> _preInitialize() async {
    try {
      print('[AudioPlayer] 预初始化音频播放器...');

      // 配置音频会话（关键！避免与 RTMP 推流冲突）
      try {
        final session = await audio_session.AudioSession.instance;
        await session.configure(
          const audio_session.AudioSessionConfiguration(
            avAudioSessionCategory:
                audio_session.AVAudioSessionCategory.playAndRecord,
            avAudioSessionMode: audio_session.AVAudioSessionMode.voiceChat,
            androidAudioAttributes: audio_session.AndroidAudioAttributes(
              contentType: audio_session.AndroidAudioContentType.speech,
              usage: audio_session.AndroidAudioUsage.voiceCommunication,
            ),
            // 🔧 修复：使用 gain 而不是 gainTransient，避免被推流抢占焦点
            androidAudioFocusGainType:
                audio_session.AndroidAudioFocusGainType.gain,
            androidWillPauseWhenDucked: false,
          ),
        );
        print('[AudioPlayer] ✅ 音频会话配置成功（语音通信模式 + 永久焦点）');
      } catch (e) {
        print('[AudioPlayer] ⚠️ 音频会话配置失败: $e');
      }

      // 调用原生初始化
      try {
        final result = await _channel.invokeMethod<bool>('initialize');

        if (result == true) {
          isInitialized.value = true;
          print('[AudioPlayer] ✅ 原生 ExoPlayer 预初始化成功');
        } else {
          isInitialized.value = false;
          print('[AudioPlayer] ❌ 原生 ExoPlayer 预初始化失败（返回false）');
          lastError.value = '原生播放器初始化返回false';
        }
      } catch (e) {
        isInitialized.value = false;
        print('[AudioPlayer] ❌ 原生 ExoPlayer 预初始化异常: $e');
        lastError.value = e.toString();
      }
    } catch (e) {
      isInitialized.value = false;
      print('[AudioPlayer] ❌ 预初始化异常: $e');
      lastError.value = e.toString();
    }
  }

  /// 初始化音频播放器（保持兼容性，但现在只是检查状态）
  Future<bool> initialize() async {
    if (isInitialized.value) {
      print('[AudioPlayer] 播放器已初始化，跳过');
      return true;
    }

    // 如果未初始化，重新初始化
    await _preInitialize();
    return isInitialized.value;
  }

  /// 开始播放音频流（用于对讲接收）
  Future<bool> startPlaying(String url) async {
    try {
      print('[AudioPlayer] ========== 开始播放音频流 ==========');
      print('[AudioPlayer] URL: $url');
      print('[AudioPlayer] URL 类型: ${_getUrlType(url)}');

      // 确保播放器已初始化
      if (!isInitialized.value) {
        print('[AudioPlayer] ❌ 播放器未初始化，尝试初始化');
        final initialized = await initialize();
        if (!initialized) {
          print('[AudioPlayer] ❌ 播放器初始化失败');
          lastError.value = '播放器初始化失败';
          return false;
        }
      }

      _currentUrl = url;
      playStatus.value = '正在连接...';

      // 调用原生播放
      final result = await _channel.invokeMethod<bool>('startPlaying', {
        'url': url,
      });

      if (result == true) {
        print('[AudioPlayer] ✅ 原生播放器已启动');
        isPlaying.value = true;
        playStatus.value = '播放中';
        return true;
      } else {
        print('[AudioPlayer] ❌ 原生播放器启动失败');
        lastError.value = '播放器启动失败';
        playStatus.value = '播放失败';
        isPlaying.value = false;
        return false;
      }
    } catch (e) {
      print('[AudioPlayer] ❌ 播放失败: $e');
      print('[AudioPlayer] 错误类型: ${e.runtimeType}');
      lastError.value = e.toString();
      playStatus.value = '播放失败';
      isPlaying.value = false;
      return false;
    }
  }

  /// 获取 URL 类型
  String _getUrlType(String url) {
    if (url.startsWith('rtmp://')) return 'RTMP';
    if (url.startsWith('rtsp://')) return 'RTSP';
    if (url.contains('.flv')) return 'FLV';
    if (url.contains('.m3u8')) return 'HLS';
    return 'Unknown';
  }

  /// 停止播放
  Future<bool> stopPlaying() async {
    try {
      print('[AudioPlayer] ========== 停止播放 ==========');

      final result = await _channel.invokeMethod<bool>('stopPlaying');

      isPlaying.value = false;
      playStatus.value = '';
      _currentUrl = null;

      print('[AudioPlayer] ✅ 播放已停止');
      return result == true;
    } catch (e) {
      print('[AudioPlayer] ❌ 停止播放失败: $e');
      lastError.value = e.toString();
      return false;
    }
  }

  /// 设置音量（0.0 - 1.0）
  Future<void> setVolume(double volume) async {
    try {
      await _channel.invokeMethod('setVolume', {'volume': volume});
      print('[AudioPlayer] 音量设置为: $volume');
    } catch (e) {
      print('[AudioPlayer] 设置音量失败: $e');
    }
  }

  /// 测试音频输出
  Future<bool> testSound() async {
    try {
      print('[AudioPlayer] 原生 ExoPlayer 不需要测试');
      return true;
    } catch (e) {
      print('[AudioPlayer] 测试失败: $e');
      return false;
    }
  }

  /// 获取当前播放URL
  String? get currentUrl => _currentUrl;

  /// 释放资源
  Future<void> dispose() async {
    if (isPlaying.value) {
      await stopPlaying();
    }

    try {
      await _channel.invokeMethod('dispose');
      print('[AudioPlayer] 资源已释放');
    } catch (e) {
      print('[AudioPlayer] 释放资源失败: $e');
    }
  }

  @override
  void onClose() {
    dispose();
    super.onClose();
  }
}
