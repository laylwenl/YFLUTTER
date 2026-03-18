import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// 音频模式服务
/// 用于控制系统音频模式，启用/禁用对讲模式（回声消除）
class AudioModeService extends GetxService {
  static const MethodChannel _channel = MethodChannel(
    'com.nxjwxx.food_app/audio_mode',
  );

  final isIntercomMode = false.obs;

  /// 启用对讲模式
  /// 会设置系统为 MODE_IN_COMMUNICATION，自动启用 AEC（回声消除）
  Future<bool> enableIntercomMode() async {
    try {
      print('[AudioMode] 启用对讲模式（启用系统AEC）...');
      final result = await _channel.invokeMethod<bool>('enableIntercomMode');

      if (result == true) {
        isIntercomMode.value = true;
        print('[AudioMode] ✅ 对讲模式已启用（AEC已激活）');
        return true;
      } else {
        print('[AudioMode] ❌ 对讲模式启用失败');
        return false;
      }
    } catch (e) {
      print('[AudioMode] ❌ 启用对讲模式异常: $e');
      return false;
    }
  }

  /// 禁用对讲模式
  /// 恢复正常音频模式
  Future<bool> disableIntercomMode() async {
    try {
      print('[AudioMode] 禁用对讲模式...');
      final result = await _channel.invokeMethod<bool>('disableIntercomMode');

      if (result == true) {
        isIntercomMode.value = false;
        print('[AudioMode] ✅ 对讲模式已禁用');
        return true;
      } else {
        print('[AudioMode] ❌ 对讲模式禁用失败');
        return false;
      }
    } catch (e) {
      print('[AudioMode] ❌ 禁用对讲模式异常: $e');
      return false;
    }
  }

  /// 检查是否在对讲模式
  Future<bool> checkIntercomMode() async {
    try {
      final result = await _channel.invokeMethod<bool>('isInIntercomMode');
      return result ?? false;
    } catch (e) {
      print('[AudioMode] ❌ 检查对讲模式异常: $e');
      return false;
    }
  }
}
