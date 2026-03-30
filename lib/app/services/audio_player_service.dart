import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:audio_session/audio_session.dart' as audio_session;
import '../core/utils/app_logger.dart';

/// 音频播放服务（用于对讲接收）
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
    _preInitialize();
  }

  Future<void> _preInitialize() async {
    try {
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
            androidAudioFocusGainType:
                audio_session.AndroidAudioFocusGainType.gain,
            androidWillPauseWhenDucked: false,
          ),
        );
      } catch (e, stackTrace) {
        AppLogger.e('音频会话配置失败', error: e, stackTrace: stackTrace);
      }

      try {
        final result = await _channel.invokeMethod<bool>('initialize');
        if (result == true) {
          isInitialized.value = true;
        } else {
          isInitialized.value = false;
          lastError.value = '原生播放器初始化返回false';
          AppLogger.e('ExoPlayer预初始化失败');
        }
      } catch (e, stackTrace) {
        isInitialized.value = false;
        lastError.value = e.toString();
        AppLogger.e('ExoPlayer预初始化异常', error: e, stackTrace: stackTrace);
      }
    } catch (e, stackTrace) {
      isInitialized.value = false;
      lastError.value = e.toString();
      AppLogger.e('预初始化异常', error: e, stackTrace: stackTrace);
    }
  }

  Future<bool> initialize() async {
    if (isInitialized.value) return true;
    await _preInitialize();
    return isInitialized.value;
  }

  Future<bool> startPlaying(String url) async {
    try {
      if (!isInitialized.value) {
        final initialized = await initialize();
        if (!initialized) {
          lastError.value = '播放器初始化失败';
          return false;
        }
      }

      _currentUrl = url;
      playStatus.value = '正在连接...';

      final result = await _channel.invokeMethod<bool>('startPlaying', {
        'url': url,
      });

      if (result == true) {
        isPlaying.value = true;
        playStatus.value = '播放中';
        return true;
      } else {
        lastError.value = '播放器启动失败';
        playStatus.value = '播放失败';
        isPlaying.value = false;
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.e('播放失败', error: e, stackTrace: stackTrace);
      lastError.value = e.toString();
      playStatus.value = '播放失败';
      isPlaying.value = false;
      return false;
    }
  }

  String _getUrlType(String url) {
    if (url.startsWith('rtmp://')) return 'RTMP';
    if (url.startsWith('rtsp://')) return 'RTSP';
    if (url.contains('.flv')) return 'FLV';
    if (url.contains('.m3u8')) return 'HLS';
    return 'Unknown';
  }

  Future<bool> stopPlaying() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopPlaying');
      isPlaying.value = false;
      playStatus.value = '';
      _currentUrl = null;
      return result == true;
    } catch (e, stackTrace) {
      AppLogger.e('停止播放失败', error: e, stackTrace: stackTrace);
      lastError.value = e.toString();
      return false;
    }
  }

  Future<void> setVolume(double volume) async {
    try {
      await _channel.invokeMethod('setVolume', {'volume': volume});
    } catch (e, stackTrace) {
      AppLogger.e('设置音量失败', error: e, stackTrace: stackTrace);
    }
  }

  Future<bool> testSound() async {
    return true;
  }

  String? get currentUrl => _currentUrl;

  Future<void> dispose() async {
    if (isPlaying.value) {
      await stopPlaying();
    }

    try {
      await _channel.invokeMethod('dispose');
    } catch (e, stackTrace) {
      AppLogger.e('释放资源失败', error: e, stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    dispose();
    super.onClose();
  }
}
