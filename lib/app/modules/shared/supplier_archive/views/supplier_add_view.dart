import 'package:flutter/material.dart';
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
      body: Stack(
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
                  key: ValueKey('name_${controller.form['name']}'),
                  type: CommonFormItemType.text,
                  title: '供应商名称',
                  hint: '请输入供应商名称',
                  isRequire: true,
                  error: controller.formErrors['name'] ?? '',
                  controller:
                      TextEditingController(text: controller.form['name'] ?? '')
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset: (controller.form['name'] ?? '').length,
                          ),
                        ),
                  onChanged: (v) {
                    controller.form['name'] = v;
                    controller.formErrors.remove('name');
                  },
                ),
              ),
              Obx(
                () => CommonFormItem(
                  key: ValueKey('creditCode_${controller.form['creditCode']}'),
                  type: CommonFormItemType.text,
                  title: '统一社会信用代码',
                  hint: '请输入统一社会信用代码',
                  isRequire: true,
                  error: controller.formErrors['creditCode'] ?? '',
                  controller:
                      TextEditingController(
                          text: controller.form['creditCode'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset:
                                (controller.form['creditCode'] ?? '').length,
                          ),
                        ),
                  onChanged: (v) {
                    controller.form['creditCode'] = v;
                    controller.formErrors.remove('creditCode');
                  },
                ),
              ),
              Obx(
                () => CommonFormItem(
                  key: ValueKey(
                    'legalPersonName_${controller.form['legalPersonName']}',
                  ),
                  type: CommonFormItemType.text,
                  title: '联系人',
                  hint: '请输入联系人',
                  isRequire: true,
                  error: controller.formErrors['legalPersonName'] ?? '',
                  controller:
                      TextEditingController(
                          text: controller.form['legalPersonName'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset: (controller.form['legalPersonName'] ?? '')
                                .length,
                          ),
                        ),
                  onChanged: (v) {
                    controller.form['legalPersonName'] = v;
                    controller.formErrors.remove('legalPersonName');
                  },
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '联系电话',
                  hint: '请输入联系电话',
                  isRequire: true,
                  error: controller.formErrors['contactNumber'] ?? '',
                  controller:
                      TextEditingController(
                          text: controller.form['contactNumber'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset:
                                (controller.form['contactNumber'] ?? '').length,
                          ),
                        ),
                  onChanged: (v) {
                    controller.form['contactNumber'] = v;
                    controller.formErrors.remove('contactNumber');
                  },
                ),
              ),
              Obx(
                () => CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '成立日期',
                  hint: '请选择成立日期',
                  isRequire: true,
                  isEdit: true,
                  error: controller.formErrors['establishedAt'] ?? '',
                  value: controller.form['establishedAt'],
                  onTap: () {
                    controller.selectDate(context, 'establishedAt');
                    controller.formErrors.remove('establishedAt');
                  },
                ),
              ),
              Obx(
                () => CommonFormItem(
                  key: ValueKey(
                    'businessAddress_${controller.form['businessAddress']}',
                  ),
                  type: CommonFormItemType.textBlock,
                  title: '地址',
                  hint: '请输入地址',
                  isRequire: true,
                  maxCharCount: 500,
                  error: controller.formErrors['businessAddress'] ?? '',
                  controller:
                      TextEditingController(
                          text: controller.form['businessAddress'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset: (controller.form['businessAddress'] ?? '')
                                .length,
                          ),
                        ),
                  onChanged: (v) {
                    controller.form['businessAddress'] = v;
                    controller.formErrors.remove('businessAddress');
                  },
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
