import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../widgets/index.dart';
import '../controllers/change_password_controller.dart';

/// 修改密码页面
class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: '修改密码',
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
        borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: SectionTitle(title: '密码信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Column(
            children: [
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '旧密码',
                  hint: '请输入旧密码',
                  isRequire: true,
                  controller: controller.oldPasswordController,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: controller.obscureOldPassword.value,
                  rules: controller.getFieldRules('oldPassword'),
                  suffixWidget: GestureDetector(
                    onTap: controller.toggleOldPasswordVisibility,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Icon(
                        controller.obscureOldPassword.value
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20,
                        color: const Color(0xFF666666),
                      ),
                    ),
                  ),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '新密码',
                  hint: '请输入新密码',
                  isRequire: true,
                  controller: controller.newPasswordController,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: controller.obscureNewPassword.value,
                  rules: controller.getFieldRules('newPassword'),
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
                        onTap: controller.toggleNewPasswordVisibility,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Icon(
                            controller.obscureNewPassword.value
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
                  hint: '请再次输入新密码',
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
        child: Obx(
          () => BrnBigMainButton(
            title: controller.isLoading.value ? '提交中...' : '确认修改',
            onTap: controller.isLoading.value ? null : controller.submit,
          ),
        ),
      ),
    );
  }
}
