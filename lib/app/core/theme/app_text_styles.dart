import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 应用文本样式配置
class AppTextStyles {
  AppTextStyles._();

  // 标题样式
  static TextStyle get h1 => TextStyle(
        fontSize: 32.sp,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      );

  static TextStyle get h2 => TextStyle(
        fontSize: 28.sp,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      );

  static TextStyle get h3 => TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      );

  static TextStyle get h4 => TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      );

  static TextStyle get h5 => TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      );

  static TextStyle get h6 => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      );

  // 正文样式
  static TextStyle get bodyLarge => TextStyle(
        fontSize: 16.sp,
        color: Colors.black87,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontSize: 14.sp,
        color: Colors.black87,
      );

  static TextStyle get bodySmall => TextStyle(
        fontSize: 12.sp,
        color: Colors.black54,
      );

  // 按钮样式
  static TextStyle get button => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      );

  static TextStyle get buttonSmall => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      );

  // 标签样式
  static TextStyle get caption => TextStyle(
        fontSize: 12.sp,
        color: Colors.grey[600],
      );

  static TextStyle get overline => TextStyle(
        fontSize: 10.sp,
        color: Colors.grey[600],
        letterSpacing: 1.5,
      );

  // 链接样式
  static TextStyle get link => TextStyle(
        fontSize: 14.sp,
        color: Colors.blue,
        decoration: TextDecoration.underline,
      );

  // 错误样式
  static TextStyle get error => TextStyle(
        fontSize: 12.sp,
        color: Colors.red,
      );

  // 提示样式
  static TextStyle get hint => TextStyle(
        fontSize: 14.sp,
        color: Colors.grey[400],
      );
}
