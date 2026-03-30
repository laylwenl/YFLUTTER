/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-30 16:15:14
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-30 16:17:35
 * @FilePath: /food-app-flutter/lib/app/core/transitions/custom_transitions.dart
 */
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 自定义页面切换动画
class CustomTransitions {
  /// 淡入淡出 + 缩放
  static CustomTransition fadeInScale = CustomTransition(
    transitionBuilder: (context, current, next, controller) {
      return FadeTransition(
        opacity: current,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: 0.95,
            end: 1.0,
          ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic)),
          child: next,
        ),
      );
    },
  );

  /// 从右侧滑入（类似 iOS）
  static CustomTransition slideFromRight = CustomTransition(
    transitionBuilder: (context, current, next, controller) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic)),
        child: next,
      );
    },
  );

  /// 从底部滑入
  static CustomTransition slideFromBottom = CustomTransition(
    transitionBuilder: (context, current, next, controller) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic)),
        child: next,
      );
    },
  );

  /// 淡入 + 从右侧滑入（组合动画）
  static CustomTransition fadeSlideFromRight = CustomTransition(
    transitionBuilder: (context, current, next, controller) {
      return FadeTransition(
        opacity: current,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.3, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic)),
          child: next,
        ),
      );
    },
  );
}
