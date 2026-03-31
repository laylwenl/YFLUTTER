/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-30 17:02:07
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-31 11:44:33
 * @FilePath: /food-app-flutter/lib/app/controllers/app_controller.dart
 */
import 'package:get/get.dart';

import '../core/services/storage_service.dart';

/// 应用控制器 - 管理应用全局状态
class AppController extends GetxController {
  late final StorageService _storage;

  // 响应式状态
  final careMode = false.obs; // 关怀模式
  final fontSizeLevel = 0.obs; // 字体大小级别 (0: 小, 1: 中, 2: 大, 3: 特大) - 默认为0
  final examGuideVisited = false.obs; // 考试引导页是否已访问

  @override
  void onInit() {
    super.onInit();
    _initStorage();
  }

  Future<void> _initStorage() async {
    _storage = await StorageService.getInstance();
    await loadSettings();
  }

  /// 加载设置
  Future<void> loadSettings() async {
    careMode.value = _storage.getCareMode();
    fontSizeLevel.value = _storage.getFontSizeLevel();
    examGuideVisited.value = _storage.getExamGuideVisited();
  }

  /// 设置关怀模式
  Future<void> setCareMode(bool enabled) async {
    careMode.value = enabled;
    await _storage.setCareMode(enabled);
  }

  /// 切换关怀模式
  Future<void> toggleCareMode() async {
    await setCareMode(!careMode.value);
  }

  /// 设置字体大小级别
  Future<void> setFontSizeLevel(int level) async {
    if (level < 0 || level > 3) return;
    fontSizeLevel.value = level;
    await _storage.setFontSizeLevel(level);
  }

  /// 设置考试引导页访问状态
  Future<void> setExamGuideVisited(bool visited) async {
    examGuideVisited.value = visited;
    await _storage.setExamGuideVisited(visited);
  }

  /// 获取字体大小倍数
  double get fontSizeScale {
    // 如果关怀模式开启，使用更大的缩放比例
    if (careMode.value) {
      switch (fontSizeLevel.value) {
        case 0:
          return 1.2; // 小号：130%
        case 1:
          return 1.3; // 中号：150%（默认）
        case 2:
          return 1.4; // 大号：180%
        case 3:
          return 1.5; // 特大号：200%
        default:
          return 1.3;
      }
    } else {
      // 关怀模式关闭时，固定使用 100%
      return 1.0;
    }
  }

  /// 获取字体大小描述
  String get fontSizeDescription {
    switch (fontSizeLevel.value) {
      case 0:
        return '小';
      case 1:
        return '中';
      case 2:
        return '大';
      case 3:
        return '特大';
      default:
        return '中';
    }
  }
}
