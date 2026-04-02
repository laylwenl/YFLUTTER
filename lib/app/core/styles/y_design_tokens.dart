import 'package:flutter/material.dart';

/// YFlutter 核心设计变量 (Maximal Set Ready)
class YDesignTokens {
  YDesignTokens._();

  // ─── 品牌色 (Brand Colors) ──────────────────────────────────────────────────

  static const Color primary = Color(0xFF1677FF); // Ant Blue
  static const Color primaryLight = Color(0xFFE6F4FF);
  static const Color primaryDark = Color(0xFF0958D9);

  static const Color success = Color(0xFF52C41A);
  static const Color successLight = Color(0xFFF6FFED);

  static const Color warning = Color(0xFFFAAD14);
  static const Color warningLight = Color(0xFFFFFBE6);

  static const Color error = Color(0xFFF5222D);
  static const Color errorLight = Color(0xFFFFF1F0);

  static const Color info = Color(0xFF1677FF);

  // ─── 中性色 (Neutral - Light) ──────────────────────────────────────────────

  static const Color textBody = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF595959);
  static const Color textTertiary = Color(0xFF8C8C8C);
  static const Color textPlaceholder = Color(0xFFBFBFBF);
  static const Color textDisabled = Color(0xFFD9D9D9);

  static const Color background = Color(0xFFF5F5F5); // 页面背景
  static const Color card = Color(0xFFFFFFFF); // 容器背景
  static const Color divider = Color(0xFFF0F0F0); // 分割线
  static const Color border = Color(0xFFD9D9D9); // 标准边框

  // ─── 中性色 (Neutral - Dark) ───────────────────────────────────────────────

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkCard = Color(0xFF141414);
  static const Color darkDivider = Color(0xFF303030);
  static const Color darkBorder = Color(0xFF424242);
  static const Color darkTextBody = Color(0xFFE5E5E5);
  static const Color darkTextSecondary = Color(0xFFA6A6A6);

  // ─── 间距与布局 (Spacing) ──────────────────────────────────────────────────

  static const double spacingBase = 6.0; // Adjusted for 12px grid (12/2)
  static const double spacingXXS = 2.0;
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 12.0; // Core "Medium" spacing changed to 12
  static const double spacingL = 24.0;
  static const double spacingXL = 36.0; // Adjusted for 12px grid
  static const double spacingXXL = 48.0;

  // ─── 圆角 (Radius) ─────────────────────────────────────────────────────────

  static const double radiusXS = 2.0;
  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 12.0;
  static const double radiusXL = 16.0;
  static const double radiusCircle = 999.0;

  // ─── 字体规模 (Typography Scale) ───────────────────────────────────────────

  static const double fontXS = 10.0;
  static const double fontS = 12.0;
  static const double fontBase = 14.0;
  static const double fontM = 16.0;
  static const double fontL = 18.0;
  static const double fontXL = 20.0;
  static const double fontXXL = 24.0;
  static const double fontH1 = 32.0;

  // ─── 阴影 (Shadows) ────────────────────────────────────────────────────────

  static List<BoxShadow> get shadowLow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get shadowMedium => [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ];
}

/// Y-Design 通用警告/反馈类型
enum YAlertType { info, success, warning, error }
