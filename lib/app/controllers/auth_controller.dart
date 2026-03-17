import 'package:get/get.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_exception.dart';
import '../core/utils/toast_util.dart';
import '../core/utils/route_util.dart';
import '../data/models/auth_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';

/// 认证控制器 - 管理登录状态和Token
class AuthController extends GetxController {
  final AuthRepository _repository = AuthRepository();

  // 响应式状态
  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final Rx<EnterpriseModel?> enterprise = Rx<EnterpriseModel?>(null);

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  /// 检查登录状态
  Future<void> checkLoginStatus() async {
    final loggedIn = await _repository.isLoggedIn();
    isLoggedIn.value = loggedIn;

    if (loggedIn) {
      // 加载本地用户信息
      await loadLocalUserInfo();
    }
  }

  /// 加载本地用户信息
  Future<void> loadLocalUserInfo() async {
    final user = await _repository.getLocalUserInfo();
    final ent = await _repository.getLocalEnterprise();

    currentUser.value = user;
    enterprise.value = ent;
  }

  /// 用户登录
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      // 调用登录接口
      final loginForm = LoginForm(username: username, password: password);

      await _repository.login(loginForm);

      // 获取用户信息
      final user = await _repository.getUserInfo();
      currentUser.value = user;

      // 加载企业信息
      final ent = await _repository.getLocalEnterprise();
      enterprise.value = ent;

      // 更新登录状态
      isLoggedIn.value = true;

      // 不在这里显示提示，由调用方显示
      return true;
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
      return false;
    } catch (e) {
      ToastUtil.error('登录失败');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// 退出登录(不跳转,由调用方处理跳转)
  Future<void> logoutWithoutNavigation() async {
    isLoading.value = true;
    try {
      await _repository.logout();

      // 清除状态
      isLoggedIn.value = false;
      currentUser.value = null;
      enterprise.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// 退出登录
  Future<void> logout() async {
    try {
      isLoading.value = true;

      await _repository.logout();

      // 清除状态
      isLoggedIn.value = false;
      currentUser.value = null;
      enterprise.value = null;

      // 跳转到登录页
      Get.offAllNamed(AppConstants.routeLogin);

      ToastUtil.success('已退出登录');
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('退出登录失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 刷新用户信息
  Future<void> refreshUserInfo() async {
    try {
      final user = await _repository.getUserInfo();
      currentUser.value = user;
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('刷新用户信息失败');
    }
  }

  /// 修改密码
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;

      await _repository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      isLoading.value = false;

      ToastUtil.success('密码修改成功，请重新登录');

      // 延迟一下再退出登录，确保提示显示
      await Future.delayed(const Duration(milliseconds: 1500));

      // 退出登录
      await logout();

      return true;
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
      return false;
    } catch (e) {
      ToastUtil.error('修改密码失败');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// 注册
  Future<bool> register(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;

      await _repository.register(data);

      ToastUtil.success('注册成功，请登录');
      return true;
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
      return false;
    } catch (e) {
      ToastUtil.error('注册失败');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// 保存企业信息
  Future<void> saveEnterprise(EnterpriseModel ent) async {
    await _repository.saveEnterprise(ent);
    enterprise.value = ent;
  }

  /// 企业角色编码白名单
  static const List<String> enterpriseRoleCodes = [
    'ENTERPRISE_HEAD', // 企业负责人
    'FOOD_SAFETY_DIRECTOR', // 食品安全总监
    'FOOD_SAFETY_OFFICER', // 食品安全员
    'FOOD_INDUSTRY_PERSONNEL', // 食品从业人员
  ];

  /// 监管角色编码白名单
  static const List<String> supervisionRoleCodes = [
    'MARKET_SUPERVISION', // 基层市场监管执法人员
    'PRODUCTION_SUPERVISION', // 食品生产监管人员
    'CIRCULATION_SUPERVISION', // 食品流通监管人员
    'CATERING_SUPERVISION', // 餐饮服务监管人员
  ];

  /// 超级管理员角色编码
  static const String superAdminRoleCode = 'SUPER_ADMIN';

  /// 获取用户角色
  String? get userRole => currentUser.value?.roleCategory;

  /// 获取用户角色编码
  String? get userRoleCode => currentUser.value?.roleCode;

  /// 是否是超级管理员
  bool get isSuperAdmin {
    return userRoleCode == superAdminRoleCode;
  }

  /// 是否是企业侧用户
  bool get isBusiness {
    if (userRoleCode == null) return false;
    return enterpriseRoleCodes.contains(userRoleCode);
  }

  /// 是否是监管侧用户
  bool get isSupervision {
    if (userRoleCode == null) return false;
    return supervisionRoleCodes.contains(userRoleCode);
  }

  /// 获取首页路由
  String get homeRoute {
    return RouteUtil.getHomePageByRole(
      roleCategory: userRole,
      roleCode: userRoleCode,
    );
  }

  /// 获取企业类型
  String? get enterpriseType => enterprise.value?.enterpriseType;

  /// 获取用户信息
  UserModel? get userInfo => currentUser.value;
}
