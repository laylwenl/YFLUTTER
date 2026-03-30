import 'package:get/get.dart';

import '../modules/business/home/bindings/business_home_binding.dart';
import '../modules/business/home/views/business_home_view.dart';
import '../modules/change_password/bindings/change_password_binding.dart';
import '../modules/change_password/views/change_password_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/me/bindings/me_binding.dart';
import '../modules/me/views/me_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/supervision/enforcement_records/bindings/supervision_enforcement_records_binding.dart';
import '../modules/supervision/enforcement_records/views/supervision_enforcement_records_view.dart';
import '../modules/supervision/file_management/bindings/supervision_file_management_binding.dart';
import '../modules/supervision/file_management/views/supervision_file_management_view.dart';
import '../modules/supervision/home/bindings/supervision_home_binding.dart';
import '../modules/supervision/home/views/supervision_home_view.dart';
import '../modules/supervision/location_center/bindings/supervision_location_center_binding.dart';
import '../modules/supervision/location_center/views/supervision_location_center_view.dart';
import '../modules/supervision/realtime_enforcement/bindings/realtime_enforcement_binding.dart';
import '../modules/supervision/realtime_enforcement/views/realtime_enforcement_view.dart';
import '../modules/supervision/enterprise_archive/bindings/enterprise_archive_binding.dart';
import '../modules/supervision/enterprise_archive/bindings/enterprise_detail_binding.dart';
import '../modules/supervision/enterprise_archive/bindings/enterprise_add_binding.dart';
import '../modules/supervision/enterprise_archive/views/enterprise_archive_view.dart';
import '../modules/supervision/enterprise_archive/views/enterprise_detail_view.dart';
import '../modules/supervision/enterprise_archive/views/enterprise_add_view.dart';
import '../modules/supervision/enterprise_claim/bindings/enterprise_claim_binding.dart';
import '../modules/supervision/enterprise_claim/views/enterprise_claim_view.dart';
import '../modules/supervision/trace_query/bindings/trace_query_binding.dart';
import '../modules/supervision/trace_query/bindings/trace_detail_binding.dart';
import '../modules/supervision/trace_query/bindings/supplier_foods_binding.dart';
import '../modules/supervision/trace_query/bindings/food_trace_timeline_binding.dart';
import '../modules/supervision/trace_query/views/trace_query_view.dart';
import '../modules/supervision/trace_query/views/trace_detail_view.dart';
import '../modules/supervision/trace_query/views/supplier_foods_view.dart';
import '../modules/supervision/trace_query/views/food_trace_timeline_view.dart';
import '../modules/shared/food_archive/bindings/food_archive_binding.dart';
import '../modules/shared/food_archive/bindings/food_detail_binding.dart';
import '../modules/shared/food_archive/bindings/food_add_binding.dart';
import '../modules/shared/food_archive/views/food_archive_view.dart';
import '../modules/shared/food_archive/views/food_detail_view.dart';
import '../modules/shared/food_archive/views/food_add_view.dart';
import '../modules/shared/supplier_archive/bindings/supplier_archive_binding.dart';
import '../modules/shared/supplier_archive/bindings/supplier_detail_binding.dart';
import '../modules/shared/supplier_archive/bindings/supplier_add_binding.dart';
import '../modules/shared/supplier_archive/views/supplier_archive_view.dart';
import '../modules/shared/supplier_archive/views/supplier_detail_view.dart';
import '../modules/shared/supplier_archive/views/supplier_add_view.dart';
import '../modules/business/purchase_ledger/bindings/purchase_ledger_binding.dart';
import '../modules/business/purchase_ledger/bindings/purchase_detail_binding.dart';
import '../modules/business/purchase_ledger/bindings/purchase_add_binding.dart';
import '../modules/business/purchase_ledger/views/purchase_ledger_view.dart';
import '../modules/business/purchase_ledger/views/purchase_detail_view.dart';
import '../modules/business/purchase_ledger/views/purchase_add_view.dart';
import '../modules/business/exam/main/bindings/exam_main_binding.dart';
import '../modules/business/exam/main/views/exam_main_view.dart';
import '../modules/business/exam/guide/bindings/exam_guide_binding.dart';
import '../modules/business/exam/guide/views/exam_guide_view.dart';
import '../modules/business/exam/rules/bindings/exam_rules_binding.dart';
import '../modules/business/exam/rules/views/exam_rules_view.dart';
import '../modules/business/exam/paper/bindings/exam_paper_binding.dart';
import '../modules/business/exam/paper/views/exam_paper_view.dart';
import '../modules/business/exam/detail/bindings/exam_detail_binding.dart';
import '../modules/business/exam/detail/views/exam_detail_view.dart';
import '../modules/business/exam/notice_detail/bindings/notice_detail_binding.dart';
import '../modules/business/exam/notice_detail/views/notice_detail_view.dart';
import '../modules/business/exam/course_list/bindings/course_list_binding.dart';
import '../modules/business/exam/course_list/views/course_list_view.dart';
import '../modules/business/exam/course_detail/bindings/course_detail_binding.dart';
import '../modules/business/exam/course_detail/views/course_detail_view.dart';
import '../modules/business/exam/document_learn/bindings/document_learn_binding.dart';
import '../modules/business/exam/document_learn/views/document_learn_view.dart';
import '../modules/business/exam/video_learn/bindings/video_learn_binding.dart';
import '../modules/business/exam/video_learn/views/video_learn_view.dart';
import '../widgets/common_selector/common_selector_binding.dart';
import '../widgets/common_selector/common_selector_view.dart';
import '../widgets/paginated_selector/paginated_selector_binding.dart';
import '../widgets/paginated_selector/paginated_selector_view.dart';
import '../widgets/tree_selector/tree_selector_binding.dart';
import '../widgets/tree_selector/tree_selector_view.dart';
import '../modules/agreement/user/bindings/user_agreement_binding.dart';
import '../modules/agreement/user/views/user_agreement_view.dart';
import '../modules/agreement/privacy/bindings/privacy_policy_binding.dart';
import '../modules/agreement/privacy/views/privacy_policy_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LOGIN;

  static final routes = [
    // 登录页
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),

    // 注册页
    GetPage(
      name: _Paths.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),

    // 监管侧首页
    GetPage(
      name: _Paths.SUPERVISION_HOME,
      page: () => const SupervisionHomeView(),
      binding: SupervisionHomeBinding(),
    ),

    // 实时执法
    GetPage(
      name: _Paths.REALTIME_ENFORCEMENT,
      page: () => const RealtimeEnforcementView(),
      binding: RealtimeEnforcementBinding(),
    ),

    // 企业侧首页
    GetPage(
      name: _Paths.BUSINESS_HOME,
      page: () => const BusinessHomeView(),
      binding: BusinessHomeBinding(),
    ),

    // 我的页面
    GetPage(name: _Paths.ME, page: () => const MeView(), binding: MeBinding()),

    // 修改密码
    GetPage(
      name: _Paths.CHANGE_PASSWORD,
      page: () => const ChangePasswordView(),
      binding: ChangePasswordBinding(),
    ),
    GetPage(
      name: _Paths.SUPERVISION_FILE_MANAGEMENT,
      page: () => const SupervisionFileManagementView(),
      binding: SupervisionFileManagementBinding(),
    ),
    GetPage(
      name: _Paths.SUPERVISION_LOCATION_CENTER,
      page: () => const SupervisionLocationCenterView(),
      binding: SupervisionLocationCenterBinding(),
    ),
    GetPage(
      name: _Paths.SUPERVISION_ENFORCEMENT_RECORDS,
      page: () => const SupervisionEnforcementRecordsView(),
      binding: SupervisionEnforcementRecordsBinding(),
    ),

    // 企业档案
    GetPage(
      name: _Paths.ENTERPRISE_ARCHIVE,
      page: () => const EnterpriseArchiveView(),
      binding: EnterpriseArchiveBinding(),
    ),
    GetPage(
      name: _Paths.ENTERPRISE_DETAIL,
      page: () => EnterpriseDetailView(),
      binding: EnterpriseDetailBinding(),
    ),
    GetPage(
      name: _Paths.ENTERPRISE_ADD,
      page: () => const EnterpriseAddView(),
      binding: EnterpriseAddBinding(),
    ),

    // 企业认领
    GetPage(
      name: _Paths.ENTERPRISE_CLAIM,
      page: () => const EnterpriseClaimView(),
      binding: EnterpriseClaimBinding(),
    ),

    // 追溯查询
    GetPage(
      name: _Paths.TRACE_QUERY,
      page: () => const TraceQueryView(),
      binding: TraceQueryBinding(),
    ),
    GetPage(
      name: _Paths.TRACE_DETAIL,
      page: () => const TraceDetailView(),
      binding: TraceDetailBinding(),
    ),
    GetPage(
      name: _Paths.SUPPLIER_FOODS,
      page: () => const SupplierFoodsView(),
      binding: SupplierFoodsBinding(),
    ),
    GetPage(
      name: _Paths.FOOD_TRACE_TIMELINE,
      page: () => const FoodTraceTimelineView(),
      binding: FoodTraceTimelineBinding(),
    ),

    // 食品档案
    GetPage(
      name: _Paths.FOOD_ARCHIVE,
      page: () => const FoodArchiveView(),
      binding: FoodArchiveBinding(),
    ),
    GetPage(
      name: _Paths.FOOD_DETAIL,
      page: () => FoodDetailView(),
      binding: FoodDetailBinding(),
    ),
    GetPage(
      name: _Paths.FOOD_ADD,
      page: () => const FoodAddView(),
      binding: FoodAddBinding(),
    ),

    // 供应商档案
    GetPage(
      name: _Paths.SUPPLIER_ARCHIVE,
      page: () => const SupplierArchiveView(),
      binding: SupplierArchiveBinding(),
    ),
    GetPage(
      name: _Paths.SUPPLIER_DETAIL,
      page: () => SupplierDetailView(),
      binding: SupplierDetailBinding(),
    ),
    GetPage(
      name: _Paths.SUPPLIER_ADD,
      page: () => const SupplierAddView(),
      binding: SupplierAddBinding(),
    ),

    // 进货台账
    GetPage(
      name: _Paths.PURCHASE_LEDGER,
      page: () => const PurchaseLedgerView(),
      binding: PurchaseLedgerBinding(),
    ),
    GetPage(
      name: _Paths.PURCHASE_DETAIL,
      page: () => PurchaseDetailView(),
      binding: PurchaseDetailBinding(),
    ),
    GetPage(
      name: _Paths.PURCHASE_ADD,
      page: () => const PurchaseAddView(),
      binding: PurchaseAddBinding(),
    ),

    // 培训考试
    GetPage(
      name: _Paths.EXAM_HOME,
      page: () => const ExamMainView(),
      binding: ExamMainBinding(),
    ),
    GetPage(
      name: _Paths.EXAM_GUIDE,
      page: () => const ExamGuideView(),
      binding: ExamGuideBinding(),
    ),
    GetPage(
      name: _Paths.EXAM_RULES,
      page: () => const ExamRulesView(),
      binding: ExamRulesBinding(),
    ),
    GetPage(
      name: _Paths.EXAM_PAPER,
      page: () => const ExamPaperView(),
      binding: ExamPaperBinding(),
    ),
    // 移除独立的 EXAM_TEST 和 EXAM_PROFILE 路由，它们现在是 EXAM_HOME 的子页面
    GetPage(
      name: _Paths.EXAM_DETAIL,
      page: () => const ExamDetailView(),
      binding: ExamDetailBinding(),
    ),
    GetPage(
      name: _Paths.NOTICE_DETAIL,
      page: () => const NoticeDetailView(),
      binding: NoticeDetailBinding(),
    ),
    GetPage(
      name: _Paths.COURSE_LIST,
      page: () => const CourseListView(),
      binding: CourseListBinding(),
    ),
    GetPage(
      name: _Paths.COURSE_DETAIL,
      page: () => const CourseDetailView(),
      binding: CourseDetailBinding(),
      preventDuplicates: true,
      transition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 250),
    ),
    GetPage(
      name: _Paths.DOCUMENT_LEARN,
      page: () => const DocumentLearnView(),
      binding: DocumentLearnBinding(),
      preventDuplicates: true,
      transition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 250),
    ),
    GetPage(
      name: _Paths.VIDEO_LEARN,
      page: () => const VideoLearnView(),
      binding: VideoLearnBinding(),
      preventDuplicates: true,
      transition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 250),
    ),

    // 公共选择器
    GetPage(
      name: _Paths.COMMON_SELECTOR,
      page: () => const CommonSelectorView(),
      binding: CommonSelectorBinding(),
    ),

    // 分页选择器
    GetPage(
      name: _Paths.PAGINATED_SELECTOR,
      page: () => const PaginatedSelectorView(),
      binding: PaginatedSelectorBinding(),
    ),

    // 树形选择器
    GetPage(
      name: _Paths.TREE_SELECTOR,
      page: () => const TreeSelectorView(),
      binding: TreeSelectorBinding(),
    ),

    // 用户协议
    GetPage(
      name: _Paths.USER_AGREEMENT,
      page: () => const UserAgreementView(),
      binding: UserAgreementBinding(),
    ),

    // 隐私政策
    GetPage(
      name: _Paths.PRIVACY_POLICY,
      page: () => const PrivacyPolicyView(),
      binding: PrivacyPolicyBinding(),
    ),
  ];
}
