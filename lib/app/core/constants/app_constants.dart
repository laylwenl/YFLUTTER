/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-30 17:02:04
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-31 10:35:02
 * @FilePath: /food-app-flutter/lib/app/core/constants/app_constants.dart
 */
/// 应用常量
class AppConstants {
  // 应用信息
  static const String appName = 'Food Sentry';
  static const String appVersion = '1.0.0';

  // 存储键
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyAccessTokenExpireTime = 'access_token_expire_time';
  static const String keyRefreshTokenExpireTime = 'refresh_token_expire_time';
  static const String keyUserInfo = 'user_info';
  static const String keyEnterprise = 'enterprise';
  static const String keyCareMode = 'care_mode';
  static const String keyFontSizeLevel = 'font_size_level';
  static const String keyExamGuideVisited = 'exam_guide_visited';

  // 路由路径（使用 Routes 常量）
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeBusinessHome = '/business/home';
  static const String routeSupervisionHome = '/supervision/home';
  static const String routeSupplierList = '/supplier/list';
  static const String routeSupplierDetail = '/supplier/detail';
  static const String routeSupplierAdd = '/supplier/add';
  static const String routeFoodList = '/food/list';
  static const String routeFoodDetail = '/food/detail';
  static const String routeFoodAdd = '/food/add';
  static const String routePurchaseList = '/purchase/list';
  static const String routePurchaseDetail = '/purchase/detail';
  static const String routePurchaseAdd = '/purchase/add';
  static const String routeExamHome = '/exam/home';
  static const String routeExamGuide = '/exam/guide';
  static const String routeExamCourseList = '/exam/course/list';
  static const String routeExamPaper = '/exam/paper';
  static const String routeProfile = '/profile';
  static const String routeChangePassword = '/change-password';
  static const String routeEnterpriseArchive = '/supervision/enterprise-archive';
  static const String routeEnterpriseDetail = '/supervision/enterprise-detail';

  // 分页配置
  static const int defaultPageSize = 10;
  static const int defaultPageNum = 1;

  // 角色类别
  static const String roleCategoryBusiness = 'business'; // 企业侧
  static const String roleCategorySupervision = 'supervision'; // 监管侧

  // 结果码
  static const int resultSuccess = 200;
  static const int resultUnauthorized = 401;
  static const int resultForbidden = 403;
  static const int resultNotFound = 404;
  static const int resultServerError = 500;

  // 间距常量
  static const double spacingXSmall = 4.0; // 超小间距
  static const double spacingSmall = 8.0; // 小间距
  static const double spacingMedium = 12.0; // 中等间距
  static const double spacingLarge = 16.0; // 大间距
  static const double spacingXLarge = 20.0; // 超大间距
  static const double spacingXXLarge = 24.0; // 特大间距

  // 圆角常量
  static const double radiusSmall = 8.0; // 小圆角
  static const double radiusMedium = 12.0; // 中等圆角
  static const double radiusLarge = 16.0; // 大圆角
  static const double radiusXLarge = 20.0; // 超大圆角

  // 字体大小常量
  static const double fontSizeSmall = 12.0; // 小字体（辅助文本）
  static const double fontSizeNormal = 13.0; // 标准字体（表单标题、输入框）
  static const double fontSizeMedium = 14.0; // 中等字体（标题）
  static const double fontSizeLarge = 16.0; // 大字体（页面标题）
  static const double fontSizeXLarge = 18.0; // 超大字体

  // 卡片阴影
  static const double cardElevation = 2.0; // 卡片阴影高度
}
