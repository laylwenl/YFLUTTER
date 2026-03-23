import 'package:permission_handler/permission_handler.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';
import 'dart:async';

/// 权限管理服务
class PermissionService extends GetxService {
  /// 请求相机权限（如果已授予则不再请求）
  Future<bool> requestCameraPermission() async {
    final currentStatus = await Permission.camera.status;
    if (currentStatus.isGranted) {
      return true;
    }
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// 请求麦克风权限（如果已授予则不再请求）
  Future<bool> requestMicrophonePermission() async {
    final currentStatus = await Permission.microphone.status;
    if (currentStatus.isGranted) {
      return true;
    }
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// 请求定位权限（如果已授予则不再请求）
  Future<bool> requestLocationPermission() async {
    final currentStatus = await Permission.location.status;
    if (currentStatus.isGranted) {
      return true;
    }
    final status = await Permission.location.request();
    return status.isGranted;
  }

  /// 请求存储权限（如果已授予则不再请求）
  Future<bool> requestStoragePermission() async {
    final currentStatus = await Permission.storage.status;
    if (currentStatus.isGranted) {
      return true;
    }
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  /// 检查相机权限
  Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// 检查麦克风权限
  Future<bool> checkMicrophonePermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  /// 检查定位权限
  Future<bool> checkLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  /// 打开应用设置
  Future<void> openSettings() async {
    await openAppSettings();
  }

  /// 显示权限被拒绝的弹窗
  Future<bool> _showPermissionDeniedDialog(String permissionName) async {
    final dialogContext = Get.context!;
    final completer = Completer<bool>();

    // 使用 scheduleMicrotask 确保对话框在下一个事件循环中显示
    // 这样可以避免与系统权限对话框的关闭事件冲突
    Future.microtask(() {
      BrnDialogManager.showConfirmDialog(
        dialogContext,
        title: '提示',
        message: '$permissionName权限已被禁止，无法使用实时执法功能',
        cancel: '退出',
        confirm: '去授权',
        onConfirm: () {
          // 关闭对话框
          Navigator.of(dialogContext, rootNavigator: true).pop();
          // 异步处理后续操作
          _handleGoToSettings();
          // 立即完成,返回false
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

  /// 处理去授权的操作
  Future<void> _handleGoToSettings() async {
    try {
      print('[PermissionService] 用户选择去授权');

      // 等待对话框完全关闭
      await Future.delayed(const Duration(milliseconds: 300));

      // 打开系统设置
      print('[PermissionService] 打开系统设置');
      await openAppSettings();
    } catch (e) {
      print('[PermissionService] 打开设置失败: $e');
    }
  }

  /// 请求实时执法所需的所有权限（串行请求，任何一项被拒绝则返回false）
  ///
  /// 返回值：
  /// - true: 所有权限已授予
  /// - false: 有权限被拒绝
  Future<bool> requestRealtimeEnforcementPermissions() async {
    try {
      print('[PermissionService] 开始请求实时执法所需的所有权限...');

      // 1. 请求相机权限
      print('[PermissionService] 请求相机权限...');
      final cameraStatus = await Permission.camera.status;
      print('[PermissionService] 相机权限当前状态: $cameraStatus');

      if (!cameraStatus.isGranted) {
        // 请求权限
        final status = await Permission.camera.request();

        // 等待系统权限对话框完全消失
        await Future.delayed(const Duration(milliseconds: 500));

        // 如果被拒绝，显示弹窗
        if (!status.isGranted) {
          print('[PermissionService] 相机权限被拒绝');
          await _showPermissionDeniedDialog('相机');
          // 无论用户选择什么，都返回false结束权限请求流程
          // 如果选择"去授权"，_handleGoToSettings已经处理了返回首页和打开设置
          // 如果选择"退出"，也返回false让控制器处理页面退出
          return false;
        }
      }

      print('[PermissionService] 相机权限: 已授予');
      await Future.delayed(const Duration(milliseconds: 300));

      // 2. 请求麦克风权限
      print('[PermissionService] 请求麦克风权限...');
      final micStatus = await Permission.microphone.status;
      print('[PermissionService] 麦克风权限当前状态: $micStatus');

      if (!micStatus.isGranted) {
        final status = await Permission.microphone.request();

        // 等待系统权限对话框完全消失
        await Future.delayed(const Duration(milliseconds: 500));

        if (!status.isGranted) {
          print('[PermissionService] 麦克风权限被拒绝');
          await _showPermissionDeniedDialog('麦克风');
          return false;
        }
      }

      print('[PermissionService] 麦克风权限: 已授予');
      await Future.delayed(const Duration(milliseconds: 300));

      // 3. 请求定位权限
      print('[PermissionService] 请求定位权限...');
      final locStatus = await Permission.location.status;
      print('[PermissionService] 定位权限当前状态: $locStatus');

      if (!locStatus.isGranted) {
        final status = await Permission.location.request();

        // 等待系统权限对话框完全消失
        await Future.delayed(const Duration(milliseconds: 500));

        if (!status.isGranted) {
          print('[PermissionService] 定位权限被拒绝');
          await _showPermissionDeniedDialog('定位');
          // 无论用户选择什么,都返回false结束权限请求流程
          return false;
        }
      }

      print('[PermissionService] 定位权限: 已授予');
      await Future.delayed(const Duration(milliseconds: 300));

      // 4. 请求存储权限
      print('[PermissionService] 请求存储权限...');
      final storageStatus = await Permission.storage.status;
      print('[PermissionService] 存储权限当前状态: $storageStatus');

      if (!storageStatus.isGranted) {
        final status = await Permission.storage.request();

        // 等待系统权限对话框完全消失
        await Future.delayed(const Duration(milliseconds: 500));

        if (!status.isGranted) {
          print('[PermissionService] 存储权限被拒绝');
          await _showPermissionDeniedDialog('存储');
          // 无论用户选择什么,都返回false结束权限请求流程
          return false;
        }
      }

      print('[PermissionService] 存储权限: 已授予');
      print('[PermissionService] ✅ 所有必需权限已授予');
      return true;
    } catch (e) {
      print('[PermissionService] ❌ 权限请求异常: $e');
      return false;
    }
  }
}
