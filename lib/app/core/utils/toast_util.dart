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
      backgroundColor: Colors.green.withValues(alpha: 0.9),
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

  /// 显示成功提示并返回上一页
  ///
  /// [message] 成功提示文案
  /// [withResult] 是否通过 result 传递 true，便于列表页根据返回结果刷新
  /// [backRoute] 可选的返回路由，如果指定则使用 offAllNamed 返回到指定路由
  ///
  /// 注意：此方法会先关闭当前页面，然后在返回后的页面上显示成功提示
  /// 这样可以避免 Toast 阻止页面关闭的问题
  static Future<void> successAndBack(
    String message, {
    bool withResult = true,
    String? backRoute,
  }) async {
    // 先关闭页面
    if (backRoute != null) {
      // 如果指定了返回路由，使用 offAllNamed 返回到指定页面
      Get.offAllNamed(backRoute);
    } else if (withResult) {
      Get.back(result: true);
    } else {
      Get.back();
    }

    // 在返回后显示提示
    await Future.delayed(const Duration(milliseconds: 100));
    success(message);
  }

  /// 显示错误提示
  static void error(String message, {Duration? duration}) {
    _closeCurrentSnackbar();
    Get.snackbar(
      '',
      message,
      titleText: const SizedBox.shrink(), // 隐藏标题
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.withValues(alpha: 0.9),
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
      backgroundColor: Colors.orange.withValues(alpha: 0.9),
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
      backgroundColor: Colors.blue.withValues(alpha: 0.9),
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
    // 先关闭之前的对话框
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }

    Get.dialog(
      PopScope(
        canPop: false,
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
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// 使用 Overlay 显示成功提示（不会阻塞返回）
  static void showSuccessOverlay(String message) {
    // 使用 overlayContext，它在页面销毁后仍然可用
    final context = Get.overlayContext;
    if (context == null) return;

    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(context).padding.top + 50,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: AnimatedOpacity(
            opacity: 1.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);

    // 2秒后自动移除
    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
    });
  }

  /// 关闭加载提示
  static void dismissLoading() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
      // 确保对话框完全关闭
      Future.delayed(const Duration(milliseconds: 100), () {
        if (Get.isDialogOpen ?? false) {
          Get.back();
        }
      });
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
      backgroundColor: backgroundColor ?? Colors.black.withValues(alpha: 0.8),
      colorText: textColor ?? Colors.white,
      duration: duration ?? const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: icon,
    );
  }
}
