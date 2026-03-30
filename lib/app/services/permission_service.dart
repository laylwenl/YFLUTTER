import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';
import 'dart:async';
import '../core/utils/app_logger.dart';

/// 权限管理服务
class PermissionService extends GetxService {
  Future<bool> requestCameraPermission() async {
    final currentStatus = await Permission.camera.status;
    if (currentStatus.isGranted) return true;
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> requestMicrophonePermission() async {
    final currentStatus = await Permission.microphone.status;
    if (currentStatus.isGranted) return true;
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<bool> requestLocationPermission() async {
    final currentStatus = await Permission.location.status;
    if (currentStatus.isGranted) return true;
    final status = await Permission.location.request();
    return status.isGranted;
  }

  Future<bool> requestStoragePermission() async {
    final currentStatus = await Permission.storage.status;
    if (currentStatus.isGranted) return true;
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  Future<bool> checkMicrophonePermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  Future<bool> checkLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }

  Future<bool> _showPermissionDeniedDialog(String permissionName) async {
    final dialogContext = Get.context!;
    final completer = Completer<bool>();

    Future.microtask(() {
      BrnDialogManager.showConfirmDialog(
        dialogContext,
        title: '提示',
        message: '$permissionName权限已被禁止，无法使用实时执法功能',
        cancel: '退出',
        confirm: '去授权',
        onConfirm: () {
          Navigator.of(dialogContext, rootNavigator: true).pop();
          _handleGoToSettings();
          completer.complete(false);
        },
        onCancel: () {
          Navigator.of(dialogContext, rootNavigator: true).pop();
          completer.complete(false);
        },
      );
    });

    return completer.future;
  }

  Future<void> _handleGoToSettings() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      await openAppSettings();
    } catch (e, stackTrace) {
      AppLogger.e('打开设置失败', error: e, stackTrace: stackTrace);
    }
  }

  Future<bool> requestRealtimeEnforcementPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      if (!cameraStatus.isGranted) {
        final status = await Permission.camera.request();
        await Future.delayed(const Duration(milliseconds: 500));
        if (!status.isGranted) {
          await _showPermissionDeniedDialog('相机');
          return false;
        }
      }

      await Future.delayed(const Duration(milliseconds: 300));

      final micStatus = await Permission.microphone.status;
      if (!micStatus.isGranted) {
        final status = await Permission.microphone.request();
        await Future.delayed(const Duration(milliseconds: 500));
        if (!status.isGranted) {
          await _showPermissionDeniedDialog('麦克风');
          return false;
        }
      }

      await Future.delayed(const Duration(milliseconds: 300));

      final locStatus = await Permission.location.status;
      if (!locStatus.isGranted) {
        final status = await Permission.location.request();
        await Future.delayed(const Duration(milliseconds: 500));
        if (!status.isGranted) {
          await _showPermissionDeniedDialog('定位');
          return false;
        }
      }

      await Future.delayed(const Duration(milliseconds: 300));

      final storageStatus = await Permission.storage.status;
      if (!storageStatus.isGranted) {
        final status = await Permission.storage.request();
        await Future.delayed(const Duration(milliseconds: 500));
        if (!status.isGranted) {
          await _showPermissionDeniedDialog('存储');
          return false;
        }
      }

      return true;
    } catch (e, stackTrace) {
      AppLogger.e('权限请求异常', error: e, stackTrace: stackTrace);
      return false;
    }
  }
}
