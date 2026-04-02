import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

enum YPopupPosition { top, bottom, left, right, center }

/// Y-Design 弹出层组件
class YPopup {
  YPopup._();

  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    YPopupPosition position = YPopupPosition.bottom,
    bool barrierDismissible = true,
    Color? barrierColor,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: barrierDismissible,
      backgroundColor: Colors.transparent,
      barrierColor: barrierColor,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        final content = Container(
          decoration: BoxDecoration(
            color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
            borderRadius: _getBorderRadius(position),
          ),
          child: child,
        );

        switch (position) {
          case YPopupPosition.bottom:
            return content;
          case YPopupPosition.top:
            return Align(
              alignment: Alignment.topCenter,
              child: content,
            );
          case YPopupPosition.center:
            return Center(child: content);
          case YPopupPosition.left:
            return Align(
              alignment: Alignment.centerLeft,
              child: content,
            );
          case YPopupPosition.right:
            return Align(
              alignment: Alignment.centerRight,
              child: content,
            );
        }
      },
    );
  }

  static BorderRadius _getBorderRadius(YPopupPosition position) {
    switch (position) {
      case YPopupPosition.bottom:
        return const BorderRadius.vertical(
          top: Radius.circular(YDesignTokens.radiusL),
        );
      case YPopupPosition.top:
        return const BorderRadius.vertical(
          bottom: Radius.circular(YDesignTokens.radiusL),
        );
      case YPopupPosition.center:
        return BorderRadius.circular(YDesignTokens.radiusL);
      case YPopupPosition.left:
        return const BorderRadius.horizontal(
          right: Radius.circular(YDesignTokens.radiusL),
        );
      case YPopupPosition.right:
        return const BorderRadius.horizontal(
          left: Radius.circular(YDesignTokens.radiusL),
        );
    }
  }
}
