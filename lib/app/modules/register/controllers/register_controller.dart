import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/utils/toast_util.dart';
import '../../../data/repositories/auth_repository.dart';

/// 企业模型
class EnterpriseModel {
  final int id;
  final String name;

  EnterpriseModel({required this.id, required this.name});

  factory EnterpriseModel.fromJson(Map<String, dynamic> json) {
    return EnterpriseModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

/// 角色模型
class RoleModel {
  final int roleId;
  final String roleName;

  RoleModel({required this.roleId, required this.roleName});

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      roleId: json['roleId'] as int,
      roleName: json['roleName'] as String,
    );
  }
}

/// 注册控制器 - 与 food-sentry-app 保持一致
class RegisterController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  // 表单控制器
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // 响应式状态
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;
  final selectedEnterprise = Rx<EnterpriseModel?>(null);
  final selectedRole = Rx<RoleModel?>(null);

  // 企业和角色列表
  final enterpriseList = <EnterpriseModel>[].obs;
  final roleList = <RoleModel>[].obs;
  final isLoadingRoles = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadRoles();
  }

  @override
  void onClose() {
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  /// 切换密码可见性
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// 切换确认密码可见性
  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  /// 加载角色列表
  Future<void> _loadRoles() async {
    isLoadingRoles.value = true;
    try {
      // TODO: 从后端 API 加载角色列表
      // final response = await http.get('/system/role/enterprise');
      // roleList.value = (response as List).map((e) => RoleModel.fromJson(e)).toList();
      
      // 临时使用模拟数据
      roleList.value = [
        RoleModel(roleId: 1, roleName: '企业管理员'),
        RoleModel(roleId: 2, roleName: '企业员工'),
        RoleModel(roleId: 3, roleName: '监管人员'),
      ];
    } catch (e) {
      ToastUtil.error('加载角色列表失败: $e');
    } finally {
      isLoadingRoles.value = false;
    }
  }

  /// 搜索企业
  Future<void> searchEnterprise(String keyword) async {
    if (keyword.trim().isEmpty) {
      enterpriseList.clear();
      return;
    }

    try {
      // TODO: 从后端 API 搜索企业
      // final response = await http.get('/trace/enterprise/search', params: {'name': keyword});
      // enterpriseList.value = (response as List).map((e) => EnterpriseModel.fromJson(e)).toList();
      
      // 临时使用模拟数据
      enterpriseList.value = [
        EnterpriseModel(id: 1, name: '测试企业A'),
        EnterpriseModel(id: 2, name: '测试企业B'),
      ];
    } catch (e) {
      ToastUtil.error('搜索企业失败: $e');
    }
  }

  /// 显示企业选择器
  void showEnterpriseSelector() {
    // 使用简单的输入对话框
    final searchController = TextEditingController();
    
    Get.dialog(
      AlertDialog(
        title: const Text('选择企业'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: '请输入企业名称搜索',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () async {
                await searchEnterprise(searchController.text);
                if (enterpriseList.isNotEmpty) {
                  Get.back();
                  _showEnterpriseList();
                }
              },
              child: const Text('搜索'),
            ),
          ],
        ),
      ),
    );
  }

  /// 显示企业列表
  void _showEnterpriseList() {
    Get.dialog(
      AlertDialog(
        title: const Text('选择企业'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: enterpriseList.length,
            itemBuilder: (context, index) {
              final enterprise = enterpriseList[index];
              return ListTile(
                title: Text(enterprise.name),
                onTap: () {
                  selectedEnterprise.value = enterprise;
                  Get.back();
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// 显示角色选择器
  void showRoleSelector() {
    if (roleList.isEmpty) {
      ToastUtil.warning('角色列表为空，请稍后重试');
      return;
    }

    Get.dialog(
      AlertDialog(
        title: const Text('选择角色'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: roleList.length,
            itemBuilder: (context, index) {
              final role = roleList[index];
              return ListTile(
                title: Text(role.roleName),
                onTap: () {
                  selectedRole.value = role;
                  Get.back();
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// 验证表单
  bool _validateForm() {
    if (selectedEnterprise.value == null) {
      ToastUtil.warning('请选择企业');
      return false;
    }
    if (selectedRole.value == null) {
      ToastUtil.warning('请选择角色');
      return false;
    }
    if (phoneController.text.trim().isEmpty) {
      ToastUtil.warning('请输入手机号');
      return false;
    }
    if (!RegExp(r'^1[3-9]\d{9}$').hasMatch(phoneController.text.trim())) {
      ToastUtil.warning('请输入正确的手机号');
      return false;
    }
    if (passwordController.text.isEmpty) {
      ToastUtil.warning('请输入密码');
      return false;
    }
    if (passwordController.text.length < 8 || passwordController.text.length > 50) {
      ToastUtil.warning('密码长度需为8-50位');
      return false;
    }
    if (!RegExp(r'(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(passwordController.text)) {
      ToastUtil.warning('密码需包含大写、小写字母和数字');
      return false;
    }
    if (passwordController.text != confirmPasswordController.text) {
      ToastUtil.warning('两次密码输入不一致');
      return false;
    }
    return true;
  }

  /// 执行注册
  Future<void> register() async {
    if (!_validateForm()) return;

    isLoading.value = true;
    try {
      final data = {
        'enterpriseId': selectedEnterprise.value!.id,
        'roleId': selectedRole.value!.roleId,
        'phone': phoneController.text.trim(),
        'password': passwordController.text,
        'username': phoneController.text.trim(), // 使用手机号作为用户名
      };

      await _authRepository.register(data);
      ToastUtil.success('注册成功');
      
      // 延迟跳转到登录页
      Future.delayed(const Duration(milliseconds: 1500), () {
        Get.back();
      });
    } catch (e) {
      ToastUtil.error('注册失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// 跳转到登录页
  void goToLogin() {
    Get.back();
  }
}
