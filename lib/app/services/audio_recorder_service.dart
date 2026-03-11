import 'dart:async';
import 'package:get/get.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

/// 录音服务
class AudioRecorderService extends GetxService {
  final _recorder = AudioRecorder();
  final isRecording = false.obs;
  final recordDuration = 0.obs;
  Timer? _durationTimer;
  String? _currentRecordPath;

  /// 开始录音
  Future<void> startRecording() async {
    try {
      // 检查权限
      if (!await _recorder.hasPermission()) {
        throw Exception('麦克风权限被拒绝');
      }

      // 生成文件路径
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentRecordPath = '${directory.path}/audio_$timestamp.m4a';

      // 开始录音
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: _currentRecordPath!,
      );

      isRecording.value = true;
      recordDuration.value = 0;

      // 开始计时
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordDuration.value++;
      });

      print('[AudioRecorder] 录音已开始: $_currentRecordPath');
    } catch (e) {
      print('[AudioRecorder] 开始录音失败: $e');
      rethrow;
    }
  }

  /// 停止录音
  Future<String?> stopRecording() async {
    try {
      _durationTimer?.cancel();
      _durationTimer = null;

      final path = await _recorder.stop();
      isRecording.value = false;

      print('[AudioRecorder] 录音已停止: $path');
      return path;
    } catch (e) {
      print('[AudioRecorder] 停止录音失败: $e');
      rethrow;
    }
  }

  /// 暂停录音
  Future<void> pauseRecording() async {
    try {
      await _recorder.pause();
      _durationTimer?.cancel();
      print('[AudioRecorder] 录音已暂停');
    } catch (e) {
      print('[AudioRecorder] 暂停录音失败: $e');
      rethrow;
    }
  }

  /// 继续录音
  Future<void> resumeRecording() async {
    try {
      await _recorder.resume();
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordDuration.value++;
      });
      print('[AudioRecorder] 录音已继续');
    } catch (e) {
      print('[AudioRecorder] 继续录音失败: $e');
      rethrow;
    }
  }

  /// 获取音量
  Future<double> getAmplitude() async {
    try {
      final amplitude = await _recorder.getAmplitude();
      return amplitude.current;
    } catch (e) {
      return 0.0;
    }
  }

  /// 格式化录音时长
  String get formatDuration {
    final minutes = recordDuration.value ~/ 60;
    final seconds = recordDuration.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _durationTimer?.cancel();
    _recorder.dispose();
    super.onClose();
  }
}
