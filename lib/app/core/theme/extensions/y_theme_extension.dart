import 'package:flutter/material.dart';
import '../../styles/y_design_tokens.dart';

/// Y-Design 自定义主题扩展
class YThemeExtension extends ThemeExtension<YThemeExtension> {
  const YThemeExtension({
    required this.primaryColor,
    required this.backgroundColor,
    required this.cardColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.radiusS,
    required this.radiusM,
    required this.radiusL,
    required this.spacingS,
    required this.spacingM,
    required this.spacingL,
  });

  final Color primaryColor;
  final Color backgroundColor;
  final Color cardColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;
  
  final double radiusS;
  final double radiusM;
  final double radiusL;
  
  final double spacingS;
  final double spacingM;
  final double spacingL;

  @override
  ThemeExtension<YThemeExtension> copyWith({
    Color? primaryColor,
    Color? backgroundColor,
    Color? cardColor,
    Color? dividerColor,
    Color? textPrimary,
    Color? textSecondary,
    double? radiusS,
    double? radiusM,
    double? radiusL,
    double? spacingS,
    double? spacingM,
    double? spacingL,
  }) {
    return YThemeExtension(
      primaryColor: primaryColor ?? this.primaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      cardColor: cardColor ?? this.cardColor,
      dividerColor: dividerColor ?? this.dividerColor,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      radiusS: radiusS ?? this.radiusS,
      radiusM: radiusM ?? this.radiusM,
      radiusL: radiusL ?? this.radiusL,
      spacingS: spacingS ?? this.spacingS,
      spacingM: spacingM ?? this.spacingM,
      spacingL: spacingL ?? this.spacingL,
    );
  }

  @override
  ThemeExtension<YThemeExtension> lerp(
    covariant ThemeExtension<YThemeExtension>? other,
    double t,
  ) {
    if (other is! YThemeExtension) return this;
    return YThemeExtension(
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t)!,
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      cardColor: Color.lerp(cardColor, other.cardColor, t)!,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      radiusS: radiusS + (other.radiusS - radiusS) * t,
      radiusM: radiusM + (other.radiusM - radiusM) * t,
      radiusL: radiusL + (other.radiusL - radiusL) * t,
      spacingS: spacingS + (other.spacingS - spacingS) * t,
      spacingM: spacingM + (other.spacingM - spacingM) * t,
      spacingL: spacingL + (other.spacingL - spacingL) * t,
    );
  }

  /// 亮色模式默认配置
  static final light = YThemeExtension(
    primaryColor: YDesignTokens.primary,
    backgroundColor: YDesignTokens.background,
    cardColor: YDesignTokens.card,
    dividerColor: YDesignTokens.divider,
    textPrimary: YDesignTokens.textBody,
    textSecondary: YDesignTokens.textSecondary,
    radiusS: YDesignTokens.radiusS,
    radiusM: YDesignTokens.radiusM,
    radiusL: YDesignTokens.radiusL,
    spacingS: YDesignTokens.spacingS,
    spacingM: YDesignTokens.spacingM,
    spacingL: YDesignTokens.spacingL,
  );

  /// 暗色模式默认配置
  static final dark = YThemeExtension(
    primaryColor: YDesignTokens.primary,
    backgroundColor: YDesignTokens.darkBackground,
    cardColor: YDesignTokens.darkCard,
    dividerColor: YDesignTokens.darkDivider,
    textPrimary: YDesignTokens.darkTextBody,
    textSecondary: YDesignTokens.darkTextSecondary,
    radiusS: YDesignTokens.radiusS,
    radiusM: YDesignTokens.radiusM,
    radiusL: YDesignTokens.radiusL,
    spacingS: YDesignTokens.spacingS,
    spacingM: YDesignTokens.spacingM,
    spacingL: YDesignTokens.spacingL,
  );
}
