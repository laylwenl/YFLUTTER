import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/supplier_add_controller.dart';
import '../widgets/supplier_certificate_upload.dart';

class SupplierAddView extends GetView<SupplierAddController> {
  const SupplierAddView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        titleWidget: Obx(
          () => Text(controller.isEdit.value ? '修改供应商' : '新增供应商'),
        ),
        title: '',
        actions: [
          // 拍照按钮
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
                    title: controller.isEdit.value ? '保存修改' : '保存供应商信息',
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
              // 供应商名称
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '供应商名称',
                  hint: '请输入供应商名称',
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
                  maxCharCount: 18,
                  rules: controller.getFieldRules('creditCode'),
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '联系人',
                  hint: '请输入联系人',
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
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textBlock,
                  title: '地址',
                  hint: '请输入地址',
                  isRequire: true,
                  maxCharCount: 500,
                  controller: controller.businessAddressController,
                  rules: controller.getFieldRules('businessAddress'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateUpload() {
    return SupplierCertificateUpload(
      key: controller.certificateUploadKey,
      certificates: controller.certificates.toList(),
      onChanged: controller.onCertificatesChanged,
      onOcrResult: controller.handleOcrResult,
    );
  }
}
