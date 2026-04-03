import 'package:flutter/material.dart';
import '../styles/y_design_tokens.dart';
import 'extensions/y_theme_extension.dart';

/// 应用主题配置
class AppTheme {
  AppTheme._();

  /// 亮色主题
  static ThemeData get lightTheme {
    const defaultTextColor = Color(0xFF232C3B); // 默认文本颜色
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: YDesignTokens.primary,
      scaffoldBackgroundColor: YDesignTokens.background,
      
      // AppBar 主题
      appBarTheme: const AppBarTheme(
        backgroundColor: YDesignTokens.card,
        foregroundColor: YDesignTokens.textBody,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: YDesignTokens.textBody, size: 20),
      ),
      
      // 卡片主题
      cardTheme: CardThemeData(
        color: YDesignTokens.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          side: const BorderSide(color: YDesignTokens.divider, width: 0.5),
        ),
      ),
      
      // 按钮主题
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: YDesignTokens.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: YDesignTokens.spacingL,
            vertical: YDesignTokens.spacingM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          ),
        ),
      ),
      
      // 输入框主题
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: YDesignTokens.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      
      // 文本主题
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: defaultTextColor,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: defaultTextColor,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: defaultTextColor,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: defaultTextColor,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: defaultTextColor,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: defaultTextColor,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: defaultTextColor,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: defaultTextColor,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: Color(0xFF666666),
        ),
      ),
      
      // 颜色方案
      colorScheme: ColorScheme.fromSeed(
        seedColor: YDesignTokens.primary,
        primary: YDesignTokens.primary,
        onPrimary: Colors.white,
        surface: YDesignTokens.background,
        onSurface: YDesignTokens.textBody,
        brightness: Brightness.light,
      ),
      extensions: [YThemeExtension.light],
    );
  }

  /// 暗色主题
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: YDesignTokens.primary,
      scaffoldBackgroundColor: YDesignTokens.darkBackground,
      
      // AppBar 主题
      appBarTheme: const AppBarTheme(
        backgroundColor: YDesignTokens.darkCard,
        foregroundColor: YDesignTokens.darkTextBody,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: YDesignTokens.darkTextBody, size: 20),
      ),
      
      // 卡片主题
      cardTheme: CardThemeData(
        color: YDesignTokens.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          side: const BorderSide(color: YDesignTokens.darkDivider, width: 0.5),
        ),
      ),
      
      // 按钮主题
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: YDesignTokens.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: YDesignTokens.spacingL,
            vertical: YDesignTokens.spacingM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          ),
        ),
      ),
      
      // 输入框主题
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: YDesignTokens.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.darkDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.darkDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: YDesignTokens.spacingM,
          vertical: YDesignTokens.spacingM,
        ),
      ),
      
      // 文本主题
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: YDesignTokens.darkTextBody),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: YDesignTokens.darkTextBody),
        displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: YDesignTokens.darkTextBody),
        headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: YDesignTokens.darkTextBody),
        headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: YDesignTokens.darkTextBody),
        titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: YDesignTokens.darkTextBody),
        bodyLarge: TextStyle(fontSize: 16, color: YDesignTokens.darkTextBody),
        bodyMedium: TextStyle(fontSize: 14, color: YDesignTokens.darkTextBody),
        bodySmall: TextStyle(fontSize: 12, color: YDesignTokens.darkTextSecondary),
      ),
      
      // 颜色方案
      colorScheme: ColorScheme.fromSeed(
        seedColor: YDesignTokens.primary,
        primary: YDesignTokens.primary,
        onPrimary: Colors.white,
        surface: YDesignTokens.darkBackground,
        onSurface: YDesignTokens.darkTextBody,
        brightness: Brightness.dark,
      ),
      extensions: [YThemeExtension.dark],
    );
  }
}
