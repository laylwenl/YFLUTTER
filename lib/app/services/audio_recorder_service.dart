import 'dart:async';
import 'package:get/get.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../core/utils/app_logger.dart';

/// 录音服务
class AudioRecorderService extends GetxService {
  final _recorder = AudioRecorder();
  final isRecording = false.obs;
  final recordDuration = 0.obs;
  Timer? _durationTimer;
  String? _currentRecordPath;

  Future<void> startRecording() async {
    try {
      if (!await _recorder.hasPermission()) {
        throw Exception('麦克风权限被拒绝');
      }

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentRecordPath = '${directory.path}/audio_$timestamp.m4a';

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

      _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordDuration.value++;
      });
    } catch (e, stackTrace) {
      AppLogger.e('开始录音失败', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<String?> stopRecording() async {
    try {
      _durationTimer?.cancel();
      _durationTimer = null;

      final path = await _recorder.stop();
      isRecording.value = false;

      return path;
    } catch (e, stackTrace) {
      AppLogger.e('停止录音失败', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<void> pauseRecording() async {
    try {
      await _recorder.pause();
      _durationTimer?.cancel();
    } catch (e, stackTrace) {
      AppLogger.e('暂停录音失败', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<void> resumeRecording() async {
    try {
      await _recorder.resume();
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordDuration.value++;
      });
    } catch (e, stackTrace) {
      AppLogger.e('继续录音失败', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<double> getAmplitude() async {
    try {
      final amplitude = await _recorder.getAmplitude();
      return amplitude.current;
    } catch (e) {
      return 0.0;
    }
  }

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
