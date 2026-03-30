import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

/// Toast 工具类
/// 基于 flutter_easyloading 封装，提供统一的提示接口
///
/// 配色方案（符合中国用户审美）：
/// - 成功：绿色 (#52C41A)
/// - 错误：红色 (#FF4D4F)
/// - 警告：橙色 (#FAAD14)
/// - 信息：蓝色 (#1890FF)
class ToastUtil {
  /// 显示成功提示（绿色 + 对勾图标）
  static void success(String message, {Duration? duration}) {
    final displayDuration = duration ?? const Duration(seconds: 2);

    EasyLoading.instance
      ..backgroundColor =
          const Color(0xFF52C41A) // 绿色
      ..textColor = Colors.white
      ..indicatorColor = Colors.white;

    EasyLoading.showSuccess(message, duration: displayDuration, dismissOnTap: true);

    // 在提示消失后再重置样式
    _resetStyleAfter(displayDuration);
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

  /// 显示错误提示（红色 + 叉号图标）
  static void error(String message, {Duration? duration}) {
    final displayDuration = duration ?? const Duration(seconds: 3);

    EasyLoading.instance
      ..backgroundColor =
          const Color(0xFFFF4D4F) // 红色
      ..textColor = Colors.white
      ..indicatorColor = Colors.white;

    EasyLoading.showError(message, duration: displayDuration, dismissOnTap: true);

    // 在提示消失后再重置样式
    _resetStyleAfter(displayDuration);
  }

  /// 显示警告提示（橙色 + 感叹号图标）
  static void warning(String message, {Duration? duration}) {
    final displayDuration = duration ?? const Duration(seconds: 2);

    EasyLoading.instance
      ..backgroundColor =
          const Color(0xFFFAAD14) // 橙色
      ..textColor = Colors.white
      ..indicatorColor = Colors.white;

    // 使用 showInfo 并自定义颜色来显示警告
    EasyLoading.showInfo(message, duration: displayDuration, dismissOnTap: true);

    // 在提示消失后再重置样式
    _resetStyleAfter(displayDuration);
  }

  /// 显示普通提示（蓝色 + 信息图标）
  static void info(String message, {Duration? duration}) {
    final displayDuration = duration ?? const Duration(seconds: 2);

    EasyLoading.instance
      ..backgroundColor =
          const Color(0xFF1890FF) // 蓝色
      ..textColor = Colors.white
      ..indicatorColor = Colors.white;

    EasyLoading.showInfo(message, duration: displayDuration, dismissOnTap: true);

    // 在提示消失后再重置样式
    _resetStyleAfter(displayDuration);
  }

  /// 显示加载提示（深灰色 + 旋转动画）
  static void loading(String message) {
    EasyLoading.instance
      ..backgroundColor =
          const Color(0xFF323232) // 深灰色
      ..textColor = Colors.white
      ..indicatorColor = Colors.white;

    EasyLoading.show(status: message, maskType: EasyLoadingMaskType.black);
  }

  /// 显示带进度的加载提示（圆形进度条 + 百分比）
  /// [value] 进度值，范围 0.0 - 1.0
  /// [status] 可选的状态文本，如 "上传中..." 或 "下载中..."
  static void progress(double value, {String? status}) {
    EasyLoading.instance
      ..backgroundColor = const Color(0xFF323232)
      ..textColor = Colors.white
      ..progressColor = Colors.white
      ..progressWidth =
          3.0 // 进度条宽度
      ..indicatorType = EasyLoadingIndicatorType.ring; // 使用圆环进度条

    // 格式化百分比显示
    final percentage = (value * 100).toStringAsFixed(0);
    final displayStatus = status != null ? '$status $percentage%' : '$percentage%';

    EasyLoading.showProgress(value, status: displayStatus, maskType: EasyLoadingMaskType.black);
  }

  /// 关闭加载提示
  static void dismissLoading() {
    EasyLoading.dismiss();
    // 立即重置样式
    EasyLoading.instance
      ..backgroundColor = const Color(0xFF323232)
      ..textColor = Colors.white
      ..indicatorColor = Colors.white
      ..progressColor = Colors.white;
  }

  /// 显示自定义 Toast
  static void show(
    String message, {
    String? title,
    Color? backgroundColor,
    Color? textColor,
    Duration? duration,
    SnackPosition? position,
    Widget? icon,
  }) {
    final displayDuration = duration ?? const Duration(seconds: 2);

    if (backgroundColor != null) {
      EasyLoading.instance.backgroundColor = backgroundColor;
    }
    if (textColor != null) {
      EasyLoading.instance.textColor = textColor;
    }

    EasyLoading.showToast(
      message,
      duration: displayDuration,
      dismissOnTap: true,
      toastPosition: EasyLoadingToastPosition.center,
      maskType: EasyLoadingMaskType.none,
    );

    // 在提示消失后再重置样式
    _resetStyleAfter(displayDuration);
  }

  /// 在指定时间后重置样式
  static void _resetStyleAfter(Duration duration) {
    Future.delayed(duration + const Duration(milliseconds: 100), () {
      EasyLoading.instance
        ..backgroundColor = const Color(0xFF323232)
        ..textColor = Colors.white
        ..indicatorColor = Colors.white
        ..progressColor = Colors.white;
    });
  }
}
