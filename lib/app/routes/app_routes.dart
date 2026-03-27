part of 'app_pages.dart';

abstract class Routes {
  Routes._();

  // 认证相关
  static const LOGIN = _Paths.LOGIN;
  static const REGISTER = _Paths.REGISTER;

  // 监管侧
  static const SUPERVISION_HOME = _Paths.SUPERVISION_HOME;
  static const REALTIME_ENFORCEMENT = _Paths.REALTIME_ENFORCEMENT;

  // 企业侧
  static const BUSINESS_HOME = _Paths.BUSINESS_HOME;

  // 个人中心
  static const ME = _Paths.ME;
  static const CHANGE_PASSWORD = _Paths.CHANGE_PASSWORD;

  // 协议相关
  static const USER_AGREEMENT = _Paths.USER_AGREEMENT;
  static const PRIVACY_POLICY = _Paths.PRIVACY_POLICY;

  // 执法相关
  static const SUPERVISION_FILE_MANAGEMENT = _Paths.SUPERVISION_FILE_MANAGEMENT;
  static const SUPERVISION_LOCATION_CENTER = _Paths.SUPERVISION_LOCATION_CENTER;
  static const SUPERVISION_ENFORCEMENT_RECORDS =
      _Paths.SUPERVISION_ENFORCEMENT_RECORDS;

  // 企业档案
  static const ENTERPRISE_ARCHIVE = _Paths.ENTERPRISE_ARCHIVE;
  static const ENTERPRISE_DETAIL = _Paths.ENTERPRISE_DETAIL;
  static const ENTERPRISE_ADD = _Paths.ENTERPRISE_ADD;

  // 企业认领
  static const ENTERPRISE_CLAIM = _Paths.ENTERPRISE_CLAIM;

  // 追溯查询
  static const TRACE_QUERY = _Paths.TRACE_QUERY;
  static const TRACE_DETAIL = _Paths.TRACE_DETAIL;
  static const SUPPLIER_FOODS = _Paths.SUPPLIER_FOODS;
  static const FOOD_TRACE_TIMELINE = _Paths.FOOD_TRACE_TIMELINE;

  // 食品档案
  static const FOOD_ARCHIVE = _Paths.FOOD_ARCHIVE;
  static const FOOD_DETAIL = _Paths.FOOD_DETAIL;
  static const FOOD_ADD = _Paths.FOOD_ADD;

  // 供应商档案
  static const SUPPLIER_ARCHIVE = _Paths.SUPPLIER_ARCHIVE;
  static const SUPPLIER_DETAIL = _Paths.SUPPLIER_DETAIL;
  static const SUPPLIER_ADD = _Paths.SUPPLIER_ADD;

  // 进货台账
  static const PURCHASE_LEDGER = _Paths.PURCHASE_LEDGER;
  static const PURCHASE_DETAIL = _Paths.PURCHASE_DETAIL;
  static const PURCHASE_ADD = _Paths.PURCHASE_ADD;

  // 培训考试
  static const EXAM_HOME = _Paths.EXAM_HOME;
  static const EXAM_GUIDE = _Paths.EXAM_GUIDE;
  static const EXAM_TEST = _Paths.EXAM_TEST;
  static const EXAM_PROFILE = _Paths.EXAM_PROFILE;
  static const EXAM_RULES = _Paths.EXAM_RULES;
  static const EXAM_PAPER = _Paths.EXAM_PAPER;
  static const EXAM_DETAIL = _Paths.EXAM_DETAIL;
  static const NOTICE_DETAIL = _Paths.NOTICE_DETAIL;
  static const COURSE_LIST = _Paths.COURSE_LIST;
  static const COURSE_DETAIL = _Paths.COURSE_DETAIL;
  static const DOCUMENT_LEARN = _Paths.DOCUMENT_LEARN;
  static const VIDEO_LEARN = _Paths.VIDEO_LEARN;

  // 公共组件
  static const COMMON_SELECTOR = _Paths.COMMON_SELECTOR;
  static const PAGINATED_SELECTOR = _Paths.PAGINATED_SELECTOR;
  static const TREE_SELECTOR = _Paths.TREE_SELECTOR;
}

abstract class _Paths {
  _Paths._();

  // 认证相关
  static const LOGIN = '/login';
  static const REGISTER = '/register';

  // 监管侧
  static const SUPERVISION_HOME = '/supervision/home';
  static const REALTIME_ENFORCEMENT = '/supervision/realtime-enforcement';

  // 企业侧
  static const BUSINESS_HOME = '/business/home';

  // 个人中心
  static const ME = '/me';
  static const CHANGE_PASSWORD = '/me/change-password';

  // 协议相关
  static const USER_AGREEMENT = '/agreement/user';
  static const PRIVACY_POLICY = '/agreement/privacy';

  // 执法相关
  static const SUPERVISION_FILE_MANAGEMENT = '/supervision/file-management';
  static const SUPERVISION_LOCATION_CENTER = '/supervision/location-center';
  static const SUPERVISION_ENFORCEMENT_RECORDS =
      '/supervision/enforcement-records';

  // 企业档案
  static const ENTERPRISE_ARCHIVE = '/supervision/enterprise-archive';
  static const ENTERPRISE_DETAIL = '/supervision/enterprise-detail';
  static const ENTERPRISE_ADD = '/supervision/enterprise-add';

  // 企业认领
  static const ENTERPRISE_CLAIM = '/supervision/enterprise-claim';

  // 追溯查询
  static const TRACE_QUERY = '/supervision/trace-query';
  static const TRACE_DETAIL = '/supervision/trace-detail';
  static const SUPPLIER_FOODS = '/supervision/supplier-foods';
  static const FOOD_TRACE_TIMELINE = '/supervision/food-trace-timeline';

  // 食品档案
  static const FOOD_ARCHIVE = '/shared/food-archive';
  static const FOOD_DETAIL = '/shared/food-detail';
  static const FOOD_ADD = '/shared/food-add';

  // 供应商档案
  static const SUPPLIER_ARCHIVE = '/shared/supplier-archive';
  static const SUPPLIER_DETAIL = '/shared/supplier-detail';
  static const SUPPLIER_ADD = '/shared/supplier-add';

  // 进货台账
  static const PURCHASE_LEDGER = '/business/purchase-ledger';
  static const PURCHASE_DETAIL = '/business/purchase-detail';
  static const PURCHASE_ADD = '/business/purchase-add';

  // 培训考试
  static const EXAM_HOME = '/business/exam/home';
  static const EXAM_GUIDE = '/business/exam/guide';
  static const EXAM_TEST = '/business/exam/test';
  static const EXAM_PROFILE = '/business/exam/profile';
  static const EXAM_RULES = '/business/exam/rules';
  static const EXAM_PAPER = '/business/exam/paper';
  static const EXAM_DETAIL = '/business/exam/detail';
  static const NOTICE_DETAIL = '/business/exam/notice-detail';
  static const COURSE_LIST = '/business/exam/course-list';
  static const COURSE_DETAIL = '/business/exam/course-detail';
  static const DOCUMENT_LEARN = '/business/exam/document-learn';
  static const VIDEO_LEARN = '/business/exam/video-learn';

  // 公共组件
  static const COMMON_SELECTOR = '/common/selector';
  static const PAGINATED_SELECTOR = '/common/paginated-selector';
  static const TREE_SELECTOR = '/common/tree-selector';
}
