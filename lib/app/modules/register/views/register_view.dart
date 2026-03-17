import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../core/constants/app_constants.dart';
import '../../../widgets/index.dart';
import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: '欢迎注册',
        actions: [
          InkWell(
            onTap: controller.generatePassword,
            child: Padding(
              padding: const EdgeInsets.only(right: AppConstants.spacingMedium),
              child: Center(
                child: Text(
                  '生成密码',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingMedium),
                child: _buildFormSection(context),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '注册信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Column(
            children: [
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '企业',
                  hint: '请选择您所在的企业',
                  isRequire: true,
                  isEdit: true,
                  value: controller.selectedEnterprise.value?.name,
                  onTap: controller.showEnterpriseSelector,
                  onClear: () {
                    controller.selectedEnterprise.value = null;
                    // 清空后重新校验
                    controller.validateField('enterprise');
                  },
                  rules: controller.getFieldRules('enterprise'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '角色',
                  hint: '请选择角色',
                  isRequire: true,
                  isEdit: true,
                  value: controller.selectedRole.value?.roleName,
                  onTap: controller.showRoleSelector,
                  onClear: () {
                    controller.selectedRole.value = null;
                    // 清空后重新校验
                    controller.validateField('role');
                  },
                  rules: controller.getFieldRules('role'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '手机号',
                  hint: '请输入手机号',
                  isRequire: true,
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  rules: controller.getFieldRules('phone'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '密码',
                  hint: '请输入密码',
                  isRequire: true,
                  controller: controller.passwordController,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: controller.obscurePassword.value,
                  rules: controller.getFieldRules('password'),
                  suffixWidget: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: controller.copyPassword,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(
                            Icons.copy,
                            size: 20,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: controller.togglePasswordVisibility,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Icon(
                            controller.obscurePassword.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 20,
                            color: const Color(0xFF666666),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '确认密码',
                  hint: '请再次输入密码',
                  isRequire: true,
                  controller: controller.confirmPasswordController,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: controller.obscureConfirmPassword.value,
                  rules: controller.getFieldRules('confirmPassword'),
                  suffixWidget: InkWell(
                    onTap: controller.toggleConfirmPasswordVisibility,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(
                        controller.obscureConfirmPassword.value
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20,
                        color: const Color(0xFF666666),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFooter(),
            const SizedBox(height: AppConstants.spacingMedium),
            Obx(
              () => BrnBigMainButton(
                title: controller.isLoading.value ? '注册中...' : '注册',
                onTap: controller.isLoading.value ? null : controller.register,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          const Text(
            '已有账号？',
            style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
          ),
          GestureDetector(
            onTap: controller.goToLogin,
            child: Text(
              '立即登录',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(Get.context!).primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
