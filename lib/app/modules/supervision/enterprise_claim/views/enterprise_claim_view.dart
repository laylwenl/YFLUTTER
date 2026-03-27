import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../../../../routes/app_pages.dart';
import '../controllers/enterprise_claim_controller.dart';

class EnterpriseClaimView extends GetView<EnterpriseClaimController> {
  const EnterpriseClaimView({super.key});

  @override
  Widget build(BuildContext context) {
    print('EnterpriseClaimView build 被调用');
    print('Controller: $controller');

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Get.offAllNamed(Routes.SUPERVISION_HOME);
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: '企业认领',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Get.offAllNamed(Routes.SUPERVISION_HOME);
            },
          ),
        ),
        body: GestureDetector(
          onTap: () {
            // 点击空白处收起键盘
            FocusScope.of(context).unfocus();
          },
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.spacingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFormSection(context),
                      const SizedBox(height: AppConstants.spacingMedium),
                      _buildSelectedEnterprises(),
                    ],
                  ),
                ),
              ),
              _buildBottomButton(),
            ],
          ),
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
            child: SectionTitle(title: '认领信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Column(
            children: [
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '选择组织机构',
                  hint: '请选择组织机构',
                  isRequire: true,
                  isEdit: true,
                  value: controller.getOrganizationLabel().isEmpty
                      ? null
                      : controller.getOrganizationLabel(),
                  onTap: () => controller.selectOrganization(context),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '认领企业',
                  hint: '请选择要认领的企业',
                  isRequire: true,
                  isEdit: true,
                  value: controller.selectedEnterprises.isEmpty
                      ? null
                      : '已认领 ${controller.selectedEnterprises.length} 家企业',
                  onTap: () => controller.selectEnterprises(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedEnterprises() {
    return Obx(() {
      if (controller.selectedEnterprises.isEmpty) {
        return const SizedBox.shrink();
      }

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
              child: Row(
                children: [
                  Expanded(
                    child: SectionTitle(
                      title: '已认领企业 (${controller.filteredEnterprises.length})',
                      marginBottom: 0,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingMedium),
                  SizedBox(
                    width: 200,
                    child: CommonSearchBar(
                      hintText: '搜索企业名称',
                      backgroundColor: Colors.white,
                      iconColor: const Color(0xFF999999),
                      textColor: const Color(0xFF333333),
                      hintTextColor: const Color(0xFF999999),
                      enableAutoSearch: true,
                      debounceMilliseconds: 500,
                      showSearchButton: false,
                      borderColor: const Color(0xFFE8E8E8),
                      borderWidth: 1,
                      onSearch: controller.onSearchChanged,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F6FF)),
            Obx(() {
              if (controller.filteredEnterprises.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLarge),
                  child: Center(
                    child: Text(
                      controller.searchKeyword.value.isEmpty
                          ? '暂无已认领企业'
                          : '未找到匹配的企业',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF999999),
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppConstants.spacingMedium),
                itemCount: controller.filteredEnterprises.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final enterprise = controller.filteredEnterprises[index];
                  // 找到在原始列表中的索引，用于删除
                  final originalIndex = controller.selectedEnterprises
                      .indexWhere((e) => e.id == enterprise.id);
                  return _buildEnterpriseCard(enterprise, originalIndex);
                },
              );
            }),
          ],
        ),
      );
    });
  }

  Widget _buildEnterpriseCard(enterprise, int index) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF8FBFF), Color(0xFFFFFFFF)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8F4FF), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题区域 - 带渐变背景
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFE8F4FF), Color(0xFFF5FAFF)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    enterprise.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                      height: 1.3,
                    ),
                  ),
                ),
                // 删除按钮
                InkWell(
                  onTap: () => controller.removeEnterprise(index),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFF999999),
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 内容区域
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildInfoRow(
                  Icons.location_on_outlined,
                  '地址',
                  enterprise.businessAddress ?? '暂无',
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  Icons.person_outline,
                  '法人',
                  enterprise.legalPersonName ?? '暂无',
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  Icons.phone_outlined,
                  '电话',
                  enterprise.contactNumber ?? '暂无',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF3C9CFF)),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF666666),
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF333333),
              height: 1.3,
            ),
          ),
        ),
      ],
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
        child: Obx(() {
          print('按钮状态: isSubmitting=${controller.isSubmitting.value}');
          return BrnBigMainButton(
            title: '提交认领',
            onTap: controller.isSubmitting.value
                ? null
                : () {
                    print('按钮被点击');
                    controller.handleSubmit();
                  },
          );
        }),
      ),
    );
  }
}
