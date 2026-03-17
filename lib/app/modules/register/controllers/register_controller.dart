import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/mixins/form_validation_mixin.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/toast_util.dart';
import '../../../core/network/dio_client.dart';
import '../../../widgets/paginated_selector/paginated_selector_binding.dart';
import '../../../widgets/paginated_selector/paginated_selector_view.dart';
import '../../../widgets/common_picker/common_single_picker.dart';

/// 企业模型
class EnterpriseModel {
  final dynamic id;
  final String name;

  EnterpriseModel({required this.id, required this.name});

  factory EnterpriseModel.fromJson(Map<String, dynamic> json) {
    return EnterpriseModel(
      id: json['id'],
      name: json['name'] as String? ?? json['enterpriseName'] as String? ?? '',
    );
  }
}

/// 角色模型
class RoleModel {
  final dynamic roleId;
  final String roleName;

  RoleModel({required this.roleId, required this.roleName});

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      roleId: json['roleId'],
      roleName: json['roleName'] as String? ?? '',
    );
  }
}

/// 注册控制器
class RegisterController extends GetxController with FormValidationMixin {
  final DioClient _dioClient = DioClient.instance;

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
  final passwordStrength = 0.obs; // 0: 弱, 1: 中, 2: 强

  // 角色列表
  final roleList = <RoleModel>[].obs;
  final isLoadingRoles = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadRoles();

    // 监听密码变化，更新强度
    passwordController.addListener(_updatePasswordStrength);

    // 使用 FormValidationMixin 添加字段校验
    addSelectFieldValidation(
      'enterprise',
      () => selectedEnterprise.value,
      FormValidators.required(() => selectedEnterprise.value, fieldName: '企业'),
    );

    addSelectFieldValidation(
      'role',
      () => selectedRole.value,
      FormValidators.required(() => selectedRole.value, fieldName: '角色'),
    );

    addFieldValidation(
      'phone',
      phoneController,
      FormValidators.phone(phoneController),
    );

    addFieldValidation(
      'password',
      passwordController,
      FormValidators.password(passwordController),
    );

    addFieldValidation(
      'confirmPassword',
      confirmPasswordController,
      FormValidators.confirmPassword(
        passwordController,
        confirmPasswordController,
      ),
    );
  }

  @override
  void onClose() {
    passwordController.removeListener(_updatePasswordStrength);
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

  /// 更新密码强度
  void _updatePasswordStrength() {
    final password = passwordController.text;
    if (password.isEmpty) {
      passwordStrength.value = 0;
      return;
    }

    int strength = 0;

    // 长度检查
    if (password.length >= 8) strength++;

    // 包含大小写字母和数字
    if (RegExp(r'(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(password)) {
      strength++;
    }

    // 包含特殊字符
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      strength++;
    }

    passwordStrength.value = strength > 2 ? 2 : strength;
  }

  /// 生成随机密码（默认12位）
  void generatePassword() {
    final password = FormValidators.generatePassword(length: 12);
    passwordController.text = password;
    confirmPasswordController.text = password;
    ToastUtil.success('密码已生成');
  }

  /// 复制密码
  void copyPassword() {
    if (passwordController.text.isEmpty) {
      ToastUtil.warning('密码为空');
      return;
    }
    Clipboard.setData(ClipboardData(text: passwordController.text));
    ToastUtil.success('密码已复制');
  }

  /// 加载角色列表
  Future<void> _loadRoles() async {
    isLoadingRoles.value = true;
    try {
      // 使用 request 方法获取原始响应，避免 DioClient 的自动解析
      final response = await _dioClient.request(
        '/system/role/enterprise',
        method: 'GET',
      );

      print('角色列表响应: ${response.data}');

      if (response.data != null && response.data is Map<String, dynamic>) {
        final responseData = response.data as Map<String, dynamic>;
        final code = responseData['code'] as int? ?? 0;

        if (code == 200) {
          // API 返回格式: {code: 200, data: [{roleId: 2, roleName: 主要负责人}]}
          final data = responseData['data'];

          if (data is List) {
            roleList.value = data
                .map((e) {
                  if (e is Map<String, dynamic>) {
                    return RoleModel.fromJson(e);
                  } else {
                    print('警告: 角色数据格式不正确: $e');
                    return null;
                  }
                })
                .whereType<RoleModel>()
                .toList();
            print('角色列表加载成功: ${roleList.length} 个角色');
          } else {
            print('角色列表数据格式错误: data 不是 List');
            ToastUtil.warning('角色数据格式错误');
          }
        } else {
          final message =
              responseData['message'] ?? responseData['msg'] ?? '加载失败';
          ToastUtil.error(message);
        }
      }
    } catch (e, stackTrace) {
      print('加载角色列表失败: $e');
      print('堆栈跟踪: $stackTrace');
      ToastUtil.error('加载角色列表失败');
    } finally {
      isLoadingRoles.value = false;
    }
  }

  /// 搜索企业 - 用于 paginated_selector
  Future<Map<String, dynamic>> searchEnterprise(
    String keyword,
    int pageNum,
    int pageSize,
  ) async {
    try {
      // 使用 request 方法获取原始响应，避免 DioClient 的自动解析
      final response = await _dioClient.request(
        '/trace/enterprise/search',
        queryParameters: {
          'name': keyword,
          'pageNum': pageNum,
          'pageSize': pageSize,
        },
        method: 'GET',
      );

      print('企业搜索响应: ${response.data}');

      if (response.data != null && response.data is Map<String, dynamic>) {
        final responseData = response.data as Map<String, dynamic>;
        final code = responseData['code'] as int? ?? 0;

        if (code == 200) {
          // API 返回格式: {code: 200, data: [{id: 102, name: A}]}
          final data = responseData['data'];

          if (data is List) {
            final list = data
                .map((e) {
                  if (e is Map<String, dynamic>) {
                    return {
                      'id': e['id'],
                      'name': e['name'] ?? e['enterpriseName'] ?? '',
                    };
                  } else {
                    print('警告: 企业数据格式不正确: $e');
                    return null;
                  }
                })
                .whereType<Map<String, dynamic>>()
                .toList();

            print('企业列表转换成功: ${list.length} 个企业');

            // 对于简单的列表响应，total 就是列表长度
            return {'list': list, 'total': list.length};
          } else if (data is Map<String, dynamic>) {
            // 如果是分页格式: {rows: [...], total: 10}
            final rows = data['rows'] as List<dynamic>? ?? [];
            final total = data['total'] as int? ?? 0;

            final list = rows
                .map((e) {
                  if (e is Map<String, dynamic>) {
                    return {
                      'id': e['id'],
                      'name': e['name'] ?? e['enterpriseName'] ?? '',
                    };
                  } else {
                    return null;
                  }
                })
                .whereType<Map<String, dynamic>>()
                .toList();

            return {'list': list, 'total': total};
          }
        } else {
          final message =
              responseData['message'] ?? responseData['msg'] ?? '搜索失败';
          ToastUtil.error(message);
        }
      }

      print('企业搜索返回空数据');
      return {'list': [], 'total': 0};
    } catch (e, stackTrace) {
      print('搜索企业失败: $e');
      print('堆栈跟踪: $stackTrace');
      ToastUtil.error('搜索企业失败');
      return {'list': [], 'total': 0};
    }
  }

  /// 显示企业选择器
  void showEnterpriseSelector() {
    Get.to(
      () => const PaginatedSelectorView(),
      binding: PaginatedSelectorBinding(),
      arguments: {
        'title': '请选择您所在的企业',
        'isMultiSelect': false,
        'selectedIds': selectedEnterprise.value != null
            ? [selectedEnterprise.value!.id]
            : [],
        'onSearch': searchEnterprise,
        'onConfirm': (List<Map<String, dynamic>> selectedItems) {
          if (selectedItems.isNotEmpty) {
            final item = selectedItems.first;
            selectedEnterprise.value = EnterpriseModel(
              id: item['id'],
              name: item['name'] as String,
            );
            // 触发企业字段校验
            validateField('enterprise');
          }
        },
      },
    );
  }

  /// 显示角色选择器
  void showRoleSelector() {
    if (roleList.isEmpty) {
      ToastUtil.warning('角色列表为空，请稍后重试');
      return;
    }

    CommonSinglePicker.show(
      context: Get.context!,
      title: '请选择角色',
      options: roleList
          .map((role) => {'label': role.roleName, 'value': role.roleId})
          .toList(),
      selectedValue: selectedRole.value?.roleId,
      onConfirm: (value) {
        final role = roleList.firstWhere(
          (r) => r.roleId.toString() == value.toString(),
        );
        selectedRole.value = role;
        // 触发角色字段校验
        validateField('role');
      },
    );
  }

  /// 验证表单
  bool _validateForm() {
    if (!validateAllFields()) {
      ToastUtil.warning('请检查表单填写');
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
        'enterpriseId': selectedEnterprise.value!.id.toString(),
        'roleId': selectedRole.value!.roleId.toString(),
        'phone': phoneController.text.trim(),
        'password': passwordController.text,
        'username': phoneController.text.trim(),
      };

      // 使用 request 方法获取完整响应
      final response = await _dioClient.request(
        '/user/register',
        data: data,
        method: 'POST',
      );

      // 提取 message
      String successMessage = '注册成功';
      if (response.data != null && response.data is Map<String, dynamic>) {
        final responseData = response.data as Map<String, dynamic>;
        successMessage =
            responseData['message'] ?? responseData['msg'] ?? successMessage;
      }

      // 清空表单数据
      _clearForm();

      // 使用 successAndBack 显示提示并返回
      await ToastUtil.successAndBack(successMessage, withResult: false);
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('注册失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 清空表单数据
  void _clearForm() {
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    selectedEnterprise.value = null;
    selectedRole.value = null;
    passwordStrength.value = 0;
  }

  /// 跳转到登录页
  void goToLogin() {
    Get.back();
  }
}
