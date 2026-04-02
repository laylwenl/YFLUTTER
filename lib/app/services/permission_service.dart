import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/utils/app_logger.dart';

/// 权限管理服务
class PermissionService {
  PermissionService._();
  static final PermissionService instance = PermissionService._();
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

  Future<bool> _showPermissionDeniedDialog(
    BuildContext context,
    String permissionName,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('提示'),
        content: Text('$permissionName权限已被禁止，请前往设置开启'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(true);
              _handleGoToSettings();
            },
            child: const Text('去授权'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _handleGoToSettings() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      await openAppSettings();
    } catch (e, stackTrace) {
      AppLogger.e('打开设置失败', error: e, stackTrace: stackTrace);
    }
  }

  /// 批量请求多个权限
  Future<bool> requestMultiplePermissions(
    BuildContext context,
    List<Permission> permissions,
  ) async {
    try {
      for (final permission in permissions) {
        final status = await permission.status;
        if (!status.isGranted) {
          final result = await permission.request();
          await Future.delayed(const Duration(milliseconds: 300));
          if (!result.isGranted) {
            await _showPermissionDeniedDialog(
              context,
              _getPermissionName(permission),
            );
            return false;
          }
        }
      }
      return true;
    } catch (e, stackTrace) {
      AppLogger.e('权限请求异常', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  String _getPermissionName(Permission permission) {
    if (permission == Permission.camera) return '相机';
    if (permission == Permission.microphone) return '麦克风';
    if (permission == Permission.location) return '定位';
    if (permission == Permission.storage) return '存储';
    return '权限';
  }
}
