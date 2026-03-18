import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/enterprise_add_controller.dart';
import '../widgets/enterprise_certificate_upload.dart';

class EnterpriseAddView extends GetView<EnterpriseAddController> {
  const EnterpriseAddView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 禁止直接返回
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // 用户尝试返回，手动处理
          controller.handleBack();
        }
      },
      child: Scaffold(
        appBar: CommonAppBar(
          titleWidget: Obx(() => Text(controller.pageTitle)),
          title: '',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: controller.handleBack,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.camera_alt),
              onPressed: controller.handleCameraClick,
              tooltip: '拍照识别',
            ),
          ],
        ),
        body: GestureDetector(
          onTap: () {
            // 点击空白处收起键盘
            FocusScope.of(context).unfocus();
          },
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: AppConstants.spacingMedium,
                  right: AppConstants.spacingMedium,
                  top: AppConstants.spacingMedium,
                  bottom: 62,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFormSection(context),
                    const SizedBox(height: AppConstants.spacingMedium),
                    _buildCertificateUpload(),
                    const SizedBox(height: AppConstants.spacingXLarge),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(AppConstants.spacingMedium),
                  child: Obx(
                    () => BrnBigMainButton(
                      title: controller.isEdit.value ? '保存修改' : '保存企业信息',
                      onTap: controller.submitting.value
                          ? null
                          : controller.handleSubmit,
                    ),
                  ),
                ),
              ),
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
            child: SectionTitle(title: '基本信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Column(
            children: [
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '企业全称',
                  hint: '请输入企业全称',
                  isRequire: true,
                  controller: controller.nameController,
                  rules: controller.getFieldRules('name'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '统一社会信用代码',
                  hint: '请输入统一社会信用代码',
                  isRequire: true,
                  controller: controller.creditCodeController,
                  rules: controller.getFieldRules('creditCode'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '法定代表人',
                  hint: '请输入法定代表人',
                  isRequire: true,
                  controller: controller.legalPersonNameController,
                  rules: controller.getFieldRules('legalPersonName'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '联系电话',
                  hint: '请输入联系电话',
                  isRequire: true,
                  controller: controller.contactNumberController,
                  rules: controller.getFieldRules('contactNumber'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '成立日期',
                  hint: '请选择成立日期',
                  isRequire: true,
                  isEdit: true,
                  value: controller.form['establishedAt'],
                  onTap: () {
                    controller.selectDate(context, 'establishedAt');
                  },
                  rules: controller.getFieldRules('establishedAt'),
                ),
              ),
              Obx(() {
                // 只有当 enterpriseCategory 有值且不为空字符串时才显示标签
                final categoryValue = controller.form['enterpriseCategory'];
                final hasValue =
                    categoryValue != null &&
                    categoryValue.toString().isNotEmpty;

                String? displayValue;
                if (hasValue) {
                  displayValue = controller.enterpriseCategoryOptions
                      .firstWhereOrNull(
                        (opt) =>
                            opt['value'].toString() == categoryValue.toString(),
                      )?['label'];
                }

                return CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '企业分类',
                  hint: '请选择企业分类',
                  isRequire: false,
                  isEdit: true,
                  value: displayValue,
                  onTap: () => controller.selectEnterpriseCategory(context),
                );
              }),
              CommonFormItem(
                type: CommonFormItemType.text,
                title: '登记机关名称',
                hint: '请输入登记机关名称',
                isRequire: false,
                controller: controller.registrationAuthorityController,
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '登记状态',
                  hint: '请选择登记状态',
                  isRequire: true,
                  isEdit: true,
                  value: controller.registerStatusOptions.firstWhereOrNull(
                    (opt) =>
                        opt['value'].toString() ==
                        controller.form['registerStatus']?.toString(),
                  )?['label'],
                  onTap: () {
                    controller.selectRegisterStatus(context);
                  },
                  rules: controller.getFieldRules('registerStatus'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '许可证号',
                  hint: '请输入许可证号',
                  isRequire: true,
                  controller: controller.licenseNumberController,
                  rules: controller.getFieldRules('licenseNumber'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '许可有效期',
                  hint: '请选择许可有效期',
                  isRequire: true,
                  isEdit: true,
                  value: controller.form['licenseExpireDate'],
                  onTap: () {
                    controller.selectDate(context, 'licenseExpireDate');
                  },
                  rules: controller.getFieldRules('licenseExpireDate'),
                ),
              ),
              ...(_buildTypeSpecificFields(context)),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '主体类型',
                  hint: '请选择主体类型',
                  isRequire: true,
                  isEdit: true,
                  value: controller.subjectTypeOptions.firstWhereOrNull(
                    (opt) =>
                        opt['value'].toString() ==
                        controller.form['subjectType']?.toString(),
                  )?['label'],
                  onTap: () {
                    controller.selectSubjectType(context);
                  },
                  rules: controller.getFieldRules('subjectType'),
                ),
              ),
              Obx(() {
                // 获取当前选中的 label
                final currentValue = controller.form['riskLevel']?.toString();
                final selectedOption = controller.riskLevelOptions
                    .firstWhereOrNull(
                      (opt) => opt['value'].toString() == currentValue,
                    );
                final selectedLabel = selectedOption?['label'] as String?;

                return CommonFormItem(
                  type: CommonFormItemType.radioPortrait,
                  title: '风险等级',
                  isRequire: false,
                  value: selectedLabel,
                  options: controller.riskLevelOptions
                      .map((opt) => opt['label'] as String)
                      .toList(),
                  onRadioChanged: (oldValue, newValue) {
                    if (newValue != null) {
                      final selectedOption = controller.riskLevelOptions
                          .firstWhereOrNull((opt) => opt['label'] == newValue);
                      if (selectedOption != null) {
                        controller.form['riskLevel'] = selectedOption['value'];
                      }
                    }
                  },
                );
              }),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.radio,
                  title: '是否清真',
                  isRequire: true,
                  value: controller.isHalalOptions.firstWhereOrNull(
                    (opt) =>
                        opt['value'].toString() ==
                        controller.form['isHalal']?.toString(),
                  )?['label'],
                  options: controller.isHalalOptions
                      .map((opt) => opt['label'] as String)
                      .toList(),
                  onRadioChanged: (oldValue, newValue) {
                    if (newValue != null) {
                      final selectedOption = controller.isHalalOptions
                          .firstWhereOrNull((opt) => opt['label'] == newValue);
                      if (selectedOption != null) {
                        controller.form['isHalal'] = selectedOption['value'];
                      }
                    }
                  },
                  rules: controller.getFieldRules('isHalal'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textBlock,
                  title: '经营地址',
                  hint: '请输入经营地址',
                  isRequire: true,
                  maxCharCount: 500,
                  controller: controller.businessAddressController,
                  rules: controller.getFieldRules('businessAddress'),
                ),
              ),
              CommonFormItem(
                type: CommonFormItemType.textBlock,
                title: '经营范围',
                hint: '请输入经营范围',
                isRequire: false,
                maxCharCount: 1000,
                controller: controller.businessScopeController,
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTypeSpecificFields(BuildContext context) {
    final type = controller.enterpriseType.value;

    if (type == '1') {
      return [
        Obx(
          () => CommonFormItem(
            type: CommonFormItemType.textSelect,
            title: '食品类别',
            hint: '请选择食品类别',
            isRequire: true,
            isEdit: true,
            value: controller.getFoodCategoryLabel(),
            onTap: () {
              controller.selectFoodCategory(context);
            },
            rules: controller.getFieldRules('foodCategory'),
          ),
        ),
        CommonFormItem(
          type: CommonFormItemType.text,
          title: '注册资本',
          hint: '请输入注册资本',
          isRequire: false,
          suffixText: '万元',
          keyboardType: TextInputType.number,
          controller: controller.registeredCapitalController,
        ),
      ];
    } else if (type == '2') {
      return [
        Obx(
          () => CommonFormItem(
            type: CommonFormItemType.textSelect,
            title: '经营项目',
            hint: '请选择经营项目',
            isRequire: true,
            isEdit: true,
            value: controller.circulationBusinessItemsOptions.firstWhereOrNull(
              (opt) =>
                  opt['value'].toString() ==
                  controller.form['businessItems']?.toString(),
            )?['label'],
            onTap: () {
              controller.selectBusinessItems(context);
            },
            rules: controller.getFieldRules('businessItems'),
          ),
        ),
        CommonFormItem(
          type: CommonFormItemType.text,
          title: '注册资本',
          hint: '请输入注册资本',
          isRequire: false,
          suffixText: '万元',
          keyboardType: TextInputType.number,
          controller: controller.registeredCapitalController,
        ),
      ];
    } else if (type == '3') {
      return [
        Obx(
          () => CommonFormItem(
            type: CommonFormItemType.textSelect,
            title: '主体业态',
            hint: '请选择主体业态',
            isRequire: true,
            isEdit: true,
            value: controller.cateringBusinessFormatOptions.firstWhereOrNull(
              (opt) =>
                  opt['value'].toString() ==
                  controller.form['businessFormat']?.toString(),
            )?['label'],
            onTap: () {
              controller.selectBusinessFormat(context);
            },
            rules: controller.getFieldRules('businessFormat'),
          ),
        ),
        CommonFormItem(
          type: CommonFormItemType.text,
          title: '注册资本',
          hint: '请输入注册资本',
          isRequire: false,
          suffixText: '万元',
          keyboardType: TextInputType.number,
          controller: controller.registeredCapitalController,
        ),
      ];
    }

    return [];
  }

  Widget _buildCertificateUpload() {
    return Obx(
      () => EnterpriseCertificateUpload(
        key: controller.certificateUploadKey,
        certificates: controller.certificates.toList(),
        onChanged: controller.onCertificatesChanged,
        onOcrResult: controller.handleOcrResult,
        enterpriseType: controller.enterpriseType.value,
        subjectType: controller.form['subjectType']?.toString(),
      ),
    );
  }
}
