import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

/// 语音播报服务
/// 使用 TTS (Text-to-Speech) 进行语音提示
class VoiceAnnouncementService extends GetxService {
  late FlutterTts _flutterTts;
  final isInitialized = false.obs;
  final isSpeaking = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initTts();
  }

  /// 初始化 TTS
  Future<void> _initTts() async {
    try {
      _flutterTts = FlutterTts();

      // 设置语言为中文
      await _flutterTts.setLanguage('zh-CN');

      // 设置语速（0.0 - 1.0，默认 0.5）
      await _flutterTts.setSpeechRate(0.5);

      // 设置音量（0.0 - 1.0，默认 1.0）
      await _flutterTts.setVolume(1.0);

      // 设置音调（0.5 - 2.0，默认 1.0）
      await _flutterTts.setPitch(1.0);

      // 监听播报状态
      _flutterTts.setStartHandler(() {
        print('[VoiceAnnouncement] ✅ 开始播报');
        isSpeaking.value = true;
      });

      _flutterTts.setCompletionHandler(() {
        print('[VoiceAnnouncement] ✅ 播报完成');
        isSpeaking.value = false;
      });

      _flutterTts.setErrorHandler((msg) {
        print('[VoiceAnnouncement] ❌ 播报错误: $msg');
        isSpeaking.value = false;
      });

      isInitialized.value = true;
      print('[VoiceAnnouncement] ✅ TTS 初始化成功');
    } catch (e) {
      print('[VoiceAnnouncement] ❌ TTS 初始化失败: $e');
    }
  }

  /// 播报文本
  Future<void> announce(String text) async {
    if (!isInitialized.value) {
      print('[VoiceAnnouncement] TTS 未初始化，跳过播报');
      return;
    }

    try {
      print('[VoiceAnnouncement] 播报: $text');
      
      // 如果正在播报，先停止
      if (isSpeaking.value) {
        await _flutterTts.stop();
      }

      await _flutterTts.speak(text);
    } catch (e) {
      print('[VoiceAnnouncement] ❌ 播报失败: $e');
    }
  }

  /// 停止播报
  Future<void> stop() async {
    if (!isInitialized.value) return;

    try {
      await _flutterTts.stop();
      isSpeaking.value = false;
    } catch (e) {
      print('[VoiceAnnouncement] ❌ 停止播报失败: $e');
    }
  }

  @override
  void onClose() {
    _flutterTts.stop();
    super.onClose();
  }
}

/// 预定义的播报文本
class Announcements {
  // 录像
  static const videoStart = '开始录像';
  static const videoStop = '结束录像';

  // 录音
  static const audioStart = '开始录音';
  static const audioStop = '结束录音';

  // 拍照
  static const photoTaken = '拍照成功';

  // 会话
  static const sessionStart = '开始执法记录';
  static const sessionEnd = '结束执法记录';

  // 错误
  static const errorNoPermission = '权限不足';
  static const errorSaveFailed = '保存失败';
}
