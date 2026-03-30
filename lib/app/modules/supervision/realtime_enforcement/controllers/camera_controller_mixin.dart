import 'package:get/get.dart';
import 'package:rtmp_streaming/camera.dart';
import '../../../../data/models/enforcement_file.dart';
import '../../../../services/location_service.dart';
import '../../../../services/file_storage_service.dart';
import '../../../../services/rtmp_streaming_service.dart';
import '../../../../services/enforcement_session_service.dart';
import '../../../../services/voice_announcement_service.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../core/utils/app_logger.dart';

/// 相机管理 Mixin
/// 负责：相机初始化、切换摄像头、拍照功能
mixin CameraControllerMixin on GetxController {
  // 需要子类提供的服务
  RtmpStreamingService get rtmpStreamingService;
  FileStorageService get fileStorageService;
  LocationService get locationService;
  EnforcementSessionService get sessionService;
  VoiceAnnouncementService get voiceService;
  RxString get deviceId;

  // 相机状态
  final isCameraInitialized = false.obs;
  final isInitializationFailed = false.obs;
  final cameraPosition = CameraLensDirection.back.obs;

  // 相机控制器（通过rtmpStreamingService获取）
  CameraController? get cameraController => rtmpStreamingService.controller;

  /// 初始化相机
  Future<bool> initializeCamera() async {
    try {
      final rtmpInitialized = await rtmpStreamingService.initialize();

      if (rtmpInitialized) {
        isCameraInitialized.value = true;

        return true;
      } else {
        AppLogger.w('RTMP推流服务初始化失败');
        Get.snackbar('错误', '相机初始化失败，请重试');
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.e('相机初始化异常', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  /// 重新初始化相机（用于生命周期恢复）
  Future<bool> reinitializeCamera() async {
    try {

      // 先释放旧的控制器
      if (cameraController != null) {
        try {
          await cameraController!.dispose();
        } catch (e, stackTrace) {
          AppLogger.e('释放旧控制器失败: $e', error: e, stackTrace: stackTrace);
        }
      }

      // 等待一下让系统完全释放相机资源
      await Future.delayed(const Duration(milliseconds: 1500));

      // 重新初始化（最多尝试 3 次）
      bool rtmpInitialized = false;
      for (int attempt = 1; attempt <= 3; attempt++) {
        rtmpInitialized = await rtmpStreamingService.initialize();

        if (rtmpInitialized) {
          break;
        } else {
          AppLogger.w('第 $attempt 次初始化失败');
          if (attempt < 3) {
            await Future.delayed(const Duration(seconds: 1));
          }
        }
      }

      if (rtmpInitialized) {
        // 等待相机完全准备好
        await Future.delayed(const Duration(milliseconds: 1000));
        return true;
      } else {
        AppLogger.e('相机重新初始化失败');
        Get.snackbar('提示', '相机初始化失败，请重启应用');
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.e('相机重新初始化异常', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  /// 切换摄像头
  Future<void> toggleCamera() async {
    try {
      // 切换相机方向
      cameraPosition.value = cameraPosition.value == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      // 使用RTMP服务切换摄像头
      await rtmpStreamingService.switchCamera();

      ToastUtil.success('已切换摄像头');
    } catch (e, stackTrace) {
      AppLogger.e('切换摄像头失败', error: e, stackTrace: stackTrace);
      ToastUtil.error('切换摄像头失败');
    }
  }

  /// 拍照
  Future<void> takePhoto() async {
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


      // 生成文件路径
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'photo_$timestamp.jpg';
      final tempPath = await fileStorageService.getTempFilePath(fileName);

      // 使用rtmp_streaming的拍照功能
      final savedPath = await rtmpStreamingService.takeSnapshot(tempPath);

      if (savedPath == null) {
        AppLogger.e('拍照失败');
        Get.snackbar('错误', '拍照失败');
        return;
      }


      // 保存文件
      final finalPath = await fileStorageService.saveFile(
        savedPath,
        fileName,
        FileType.photo,
      );

      // 获取文件大小
      final fileSize = await fileStorageService.getFileSize(finalPath);

      // 创建文件记录
      final file = EnforcementFile(
        id: 'photo_$timestamp',
        type: FileType.photo,
        filePath: finalPath,
        fileName: fileName,
        fileSize: fileSize,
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
      voiceService.announce(Announcements.photoTaken);
    } catch (e, stackTrace) {
      AppLogger.e('拍照失败', error: e, stackTrace: stackTrace);
      ToastUtil.error('拍照失败');
    }
  }

  /// 释放相机资源
  void disposeCamera() {
    cameraController?.dispose();
    rtmpStreamingService.dispose();
  }
}
