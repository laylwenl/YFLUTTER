import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/extensions/y_theme_extension.dart';
import '../../core/styles/y_design_tokens.dart';

enum YButtonType { primary, outline, text, danger }

enum YButtonSize { small, medium, large }

/// Y-Design 统一按钮组件
class YButton extends StatelessWidget {
  const YButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.type = YButtonType.primary,
    this.size = YButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isBlock = false,
    this.width,
    this.height,
  });

  final VoidCallback? onPressed;
  final String text;
  final YButtonType type;
  final YButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool isBlock;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final yTheme = theme.extension<YThemeExtension>() ?? (isDark ? YThemeExtension.dark : YThemeExtension.light);

    // ─── 尺寸配置 ────────────────────────────────────────────────────────────
    double h;
    double fontSize;
    double horizontalPadding;

    switch (size) {
      case YButtonSize.small:
        h = 32.0;
        fontSize = 12.0;
        horizontalPadding = yTheme.spacingS;
      case YButtonSize.medium:
        h = 40.0;
        fontSize = 14.0;
        horizontalPadding = yTheme.spacingM;
      case YButtonSize.large:
        h = 48.0;
        fontSize = 16.0;
        horizontalPadding = yTheme.spacingL;
    }

    // ─── 颜色配置 ────────────────────────────────────────────────────────────
    Color bgColor;
    Color textColor;
    BorderSide? border;

    if (isDisabled || isLoading) {
      bgColor = isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05);
      textColor = YDesignTokens.textDisabled;
      border = type == YButtonType.outline ? BorderSide(color: YDesignTokens.textDisabled) : null;
    } else {
      switch (type) {
        case YButtonType.primary:
          bgColor = yTheme.primaryColor;
          textColor = Colors.white;
          break;
        case YButtonType.outline:
          bgColor = Colors.transparent;
          textColor = yTheme.primaryColor;
          border = BorderSide(color: yTheme.primaryColor, width: 1.0);
          break;
        case YButtonType.text:
          bgColor = Colors.transparent;
          textColor = yTheme.primaryColor;
          break;
        case YButtonType.danger:
          bgColor = YDesignTokens.error;
          textColor = Colors.white;
          break;
      }
    }

    // ─── 触力反馈与点击 ────────────────────────────────────────────────────────
    VoidCallback? handleTap() {
      if (isDisabled || isLoading) return null;
      HapticFeedback.lightImpact();
      onPressed?.call();
      return null;
    }

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: fontSize + 2,
            height: fontSize + 2,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: fontSize + 2, color: textColor),
          const SizedBox(width: 8),
        ],
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );

    return SizedBox(
      width: isBlock ? double.infinity : width,
      height: height ?? h,
      child: Material(
        color: bgColor,
        borderRadius: border == null ? BorderRadius.circular(yTheme.radiusM) : null,
        shape: border != null
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(yTheme.radiusM),
                side: border,
              )
            : null,
        child: InkWell(
          onTap: (isDisabled || isLoading) ? null : handleTap,
          borderRadius: BorderRadius.circular(yTheme.radiusM),
          highlightColor: textColor.withValues(alpha: 0.1),
          splashColor: textColor.withValues(alpha: 0.1),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
