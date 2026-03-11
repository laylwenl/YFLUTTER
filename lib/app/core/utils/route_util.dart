import '../../routes/app_pages.dart';

/// 路由工具类
class RouteUtil {
  RouteUtil._();

  /// 企业角色编码白名单
  static const List<String> enterpriseRoleCodes = [
    'ENTERPRISE_HEAD', // 企业负责人
    'FOOD_SAFETY_DIRECTOR', // 食品安全总监
    'FOOD_SAFETY_OFFICER', // 食品安全员
    'FOOD_INDUSTRY_PERSONNEL', // 食品从业人员
  ];

  /// 根据用户角色获取首页路由
  /// 
  /// 判断逻辑：
  /// 1. 优先通过 roleCode 判断是否为企业角色
  /// 2. 通过 roleCategory 判断监管角色
  /// 3. 兼容旧的 roleCategory 判断
  /// 4. 默认返回监管侧首页
  static String getHomePageByRole({
    String? roleCategory,
    String? roleCode,
  }) {
    // 优先通过 roleCode 判断是否为企业角色
    if (roleCode != null && enterpriseRoleCodes.contains(roleCode)) {
      return Routes.BUSINESS_HOME;
    }

    // 通过 roleCategory 判断监管角色
    final roleUpper = roleCategory?.toUpperCase();

    if (roleUpper == 'SUPERVISION') {
      return Routes.SUPERVISION_HOME;
    }

    // 兼容旧的 roleCategory 判断
    if (roleUpper == 'BUSINESS_OPERATOR' || roleUpper == 'BUSINESS') {
      return Routes.BUSINESS_HOME;
    }

    // 默认返回监管侧首页
    return Routes.SUPERVISION_HOME;
  }
}
