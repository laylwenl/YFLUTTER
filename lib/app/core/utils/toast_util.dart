import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Toast 工具类
class ToastUtil {
  /// 关闭当前显示的 Snackbar（如果有）
  static void _closeCurrentSnackbar() {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
  }

  /// 显示成功提示
  static void success(String message, {Duration? duration}) {
    _closeCurrentSnackbar();
    Get.snackbar(
      '',
      message,
      titleText: const SizedBox.shrink(), // 隐藏标题
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green.withOpacity(0.9),
      colorText: Colors.white,
      messageText: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.check_circle, color: Colors.white),
    );
  }

  /// 显示错误提示
  static void error(String message, {Duration? duration}) {
    _closeCurrentSnackbar();
    Get.snackbar(
      '',
      message,
      titleText: const SizedBox.shrink(), // 隐藏标题
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.withOpacity(0.9),
      colorText: Colors.white,
      messageText: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.white),
    );
  }

  /// 显示警告提示
  static void warning(String message, {Duration? duration}) {
    _closeCurrentSnackbar();
    Get.snackbar(
      '',
      message,
      titleText: const SizedBox.shrink(), // 隐藏标题
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange.withOpacity(0.9),
      colorText: Colors.white,
      messageText: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.warning, color: Colors.white),
    );
  }

  /// 显示普通提示
  static void info(String message, {Duration? duration}) {
    _closeCurrentSnackbar();
    Get.snackbar(
      '',
      message,
      titleText: const SizedBox.shrink(), // 隐藏标题
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.blue.withOpacity(0.9),
      colorText: Colors.white,
      messageText: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.info, color: Colors.white),
    );
  }

  /// 显示加载提示
  static void loading(String message) {
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// 关闭加载提示
  static void dismissLoading() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  /// 显示自定义 Snackbar
  static void show(
    String message, {
    String? title,
    Color? backgroundColor,
    Color? textColor,
    Duration? duration,
    SnackPosition? position,
    Widget? icon,
  }) {
    _closeCurrentSnackbar();
    Get.snackbar(
      title ?? '',
      message,
      snackPosition: position ?? SnackPosition.TOP,
      backgroundColor: backgroundColor ?? Colors.black.withOpacity(0.8),
      colorText: textColor ?? Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: icon,
    );
  }
}
