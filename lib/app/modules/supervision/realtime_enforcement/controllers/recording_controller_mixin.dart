import 'dart:async';
import 'package:get/get.dart';
import 'package:rtmp_streaming/camera.dart';
import '../../../../data/models/enforcement_file.dart';
import '../../../../services/location_service.dart';
import '../../../../services/audio_recorder_service.dart';
import '../../../../services/file_storage_service.dart';
import '../../../../services/enforcement_session_service.dart';
import '../../../../services/voice_announcement_service.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../core/utils/app_logger.dart';

/// 录制管理 Mixin
/// 负责：录像功能、录音功能、录制时长计时、文件保存和管理
mixin RecordingControllerMixin on GetxController {
  // 需要子类提供的服务和属性
  AudioRecorderService get audioRecorderService;
  FileStorageService get fileStorageService;
  LocationService get locationService;
  EnforcementSessionService get sessionService;
  VoiceAnnouncementService get voiceService;
  RxString get deviceId;
  CameraController? get cameraController;
  RxBool get isCameraInitialized;

  // 录制状态
  final isRecordingVideo = false.obs;
  final isRecordingAudio = false.obs;
  final recordDuration = 0.obs;
  final videoRecordDuration = 0.obs; // 录像时长（秒）
  String? _currentVideoPath; // 当前录制的视频路径

  // 录像计时器
  Timer? _videoRecordTimer;

  /// 开始/停止录像
  Future<void> toggleVideoRecording() async {
    try {
      if (cameraController == null) {
        AppLogger.e('相机控制器为空');
        Get.snackbar('提示', '相机未初始化');
        return;
      }

      if (!isCameraInitialized.value) {
        AppLogger.e('相机未初始化');
        Get.snackbar('提示', '相机未初始化');
        return;
      }

      if (!(cameraController!.value.isInitialized ?? false)) {
        AppLogger.e('相机未就绪');
        Get.snackbar('提示', '相机未就绪');
        return;
      }

      if (isRecordingVideo.value) {
        // 停止计时器
        _videoRecordTimer?.cancel();
        _videoRecordTimer = null;
        final recordedDuration = videoRecordDuration.value;
        videoRecordDuration.value = 0;

        await cameraController!.stopVideoRecording();
        isRecordingVideo.value = false;

        // 保存视频文件到执法记录目录
        if (_currentVideoPath != null) {
          try {
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            final fileName = 'video_$timestamp.mp4';

            // 保存文件
            final savedPath = await fileStorageService.saveFile(
              _currentVideoPath!,
              fileName,
              FileType.video,
            );

            // 获取文件大小
            final fileSize = await fileStorageService.getFileSize(savedPath);

            // 创建文件记录
            final file = EnforcementFile(
              id: 'video_$timestamp',
              type: FileType.video,
              filePath: savedPath,
              fileName: fileName,
              fileSize: fileSize,
              duration: recordedDuration,
              createTime: DateTime.now(),
              location: locationService.currentLocation.value,
              deviceId: deviceId.value,
              uploaded: false,
            );

            // 保存记录
            await fileStorageService.saveEnforcementFile(file);

            // 添加到会话
            sessionService.addFileToSession(file);
          } catch (e, stackTrace) {
            AppLogger.e('保存视频文件失败', error: e, stackTrace: stackTrace);
            ToastUtil.error('保存视频失败: $e');
            return;
          } finally {
            _currentVideoPath = null;
          }
        }

        // 语音播报
        voiceService.announce(Announcements.videoStop);
      } else {
        // 生成文件路径
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'video_$timestamp.mp4';
        final videoPath = await fileStorageService.getTempFilePath(fileName);
        _currentVideoPath = videoPath;

        await cameraController!.startVideoRecording(videoPath);
        isRecordingVideo.value = true;

        // 启动计时器
        videoRecordDuration.value = 0;
        _videoRecordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          videoRecordDuration.value++;
        });

        // 语音播报
        voiceService.announce(Announcements.videoStart);
      }
    } catch (e, stackTrace) {
      AppLogger.e('录像操作失败', error: e, stackTrace: stackTrace);
      ToastUtil.error('录像操作失败');
      isRecordingVideo.value = false;
    }
  }

  /// 开始/停止录音
  Future<void> toggleAudioRecording() async {
    try {
      if (isRecordingAudio.value) {
        // 停止录音
        final audioPath = await audioRecorderService.stopRecording();
        isRecordingAudio.value = false;

        if (audioPath != null) {
          // 生成文件名
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final fileName = 'audio_$timestamp.m4a';

          // 保存文件
          final savedPath = await fileStorageService.saveFile(
            audioPath,
            fileName,
            FileType.audio,
          );

          // 获取文件大小
          final fileSize = await fileStorageService.getFileSize(savedPath);

          // 创建文件记录
          final file = EnforcementFile(
            id: 'audio_$timestamp',
            type: FileType.audio,
            filePath: savedPath,
            fileName: fileName,
            fileSize: fileSize,
            duration: audioRecorderService.recordDuration.value,
            createTime: DateTime.now(),
            location: locationService.currentLocation.value,
            deviceId: deviceId.value,
            uploaded: false,
          );

          // 保存记录
          await fileStorageService.saveEnforcementFile(file);

          // 添加到会话
          sessionService.addFileToSession(file);

          // 语音播报
          voiceService.announce(Announcements.audioStop);
        }
      } else {
        // 开始录音
        await audioRecorderService.startRecording();
        isRecordingAudio.value = true;

        // 语音播报
        voiceService.announce(Announcements.audioStart);
      }
    } catch (e, stackTrace) {
      AppLogger.e('录音操作失败', error: e, stackTrace: stackTrace);
      ToastUtil.error('录音操作失败');
      isRecordingAudio.value = false;
    }
  }

  /// 获取录音时长
  String get audioFormatDuration => audioRecorderService.formatDuration;

  /// 获取录像时长
  String get videoFormatDuration {
    final minutes = videoRecordDuration.value ~/ 60;
    final seconds = videoRecordDuration.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// 清理录制资源
  void disposeRecording() {

    // 停止录音
    if (isRecordingAudio.value) {
      audioRecorderService.stopRecording();
    }

    // 停止录像
    if (isRecordingVideo.value) {
      cameraController?.stopVideoRecording();
    }

    // 取消录像计时器
    _videoRecordTimer?.cancel();
  }
}
