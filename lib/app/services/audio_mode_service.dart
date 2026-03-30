/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-27 17:52:36
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-27 17:57:26
 * @FilePath: /food-app-flutter/lib/app/services/audio_mode_service.dart
 */
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../core/utils/app_logger.dart';

/// 音频模式服务
class AudioModeService extends GetxService {
  static const MethodChannel _channel = MethodChannel(
    'com.nxjwxx.food_app/audio_mode',
  );

  final isIntercomMode = false.obs;

  Future<bool> enableIntercomMode() async {
    try {
      final result = await _channel.invokeMethod<bool>('enableIntercomMode');
      if (result == true) {
        isIntercomMode.value = true;
        return true;
      } else {
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.e('启用对讲模式异常', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> disableIntercomMode() async {
    try {
      final result = await _channel.invokeMethod<bool>('disableIntercomMode');
      if (result == true) {
        isIntercomMode.value = false;
        return true;
      } else {
        return false;
      }
    } catch (e, stackTrace) {
      AppLogger.e('禁用对讲模式异常', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> checkIntercomMode() async {
    try {
      final result = await _channel.invokeMethod<bool>('isInIntercomMode');
      return result ?? false;
    } catch (e, stackTrace) {
      AppLogger.e('检查对讲模式异常', error: e, stackTrace: stackTrace);
      return false;
    }
  }
}
