import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import '../core/utils/app_logger.dart';

/// 语音播报服务
class VoiceAnnouncementService extends GetxService {
  late FlutterTts _flutterTts;
  final isInitialized = false.obs;
  final isSpeaking = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      _flutterTts = FlutterTts();

      await _flutterTts.setLanguage('zh-CN');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        isSpeaking.value = true;
      });

      _flutterTts.setCompletionHandler(() {
        isSpeaking.value = false;
      });

      _flutterTts.setErrorHandler((msg) {
        AppLogger.e('TTS播报错误: $msg');
        isSpeaking.value = false;
      });

      isInitialized.value = true;
    } catch (e, stackTrace) {
      AppLogger.e('TTS初始化失败', error: e, stackTrace: stackTrace);
    }
  }

  Future<void> announce(String text) async {
    if (!isInitialized.value) return;

    try {
      if (isSpeaking.value) {
        await _flutterTts.stop();
      }
      await _flutterTts.speak(text);
    } catch (e, stackTrace) {
      AppLogger.e('播报失败', error: e, stackTrace: stackTrace);
    }
  }

  Future<void> stop() async {
    if (!isInitialized.value) return;

    try {
      await _flutterTts.stop();
      isSpeaking.value = false;
    } catch (e, stackTrace) {
      AppLogger.e('停止播报失败', error: e, stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    _flutterTts.stop();
    super.onClose();
  }
}

class Announcements {
  static const videoStart = '开始录像';
  static const videoStop = '结束录像';
  static const audioStart = '开始录音';
  static const audioStop = '结束录音';
  static const photoTaken = '拍照成功';
  static const sessionStart = '开始执法记录';
  static const sessionEnd = '结束执法记录';
  static const errorNoPermission = '权限不足';
  static const errorSaveFailed = '保存失败';
}
