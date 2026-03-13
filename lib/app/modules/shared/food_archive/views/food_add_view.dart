import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/food_add_controller.dart';

class FoodAddView extends GetView<FoodAddController> {
  const FoodAddView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        titleWidget: Obx(() => Text(controller.isEdit.value ? '修改食品' : '新增食品')),
        title: '',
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
                  _buildCooperativeEnterprises(context),
                  const SizedBox(height: AppConstants.spacingMedium),
                  _buildFileUpload(),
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
                  title: controller.isEdit.value ? '保存修改' : '保存食品信息',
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
          // 使用 SectionTitle 组件
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '基本信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Obx(
            () => Column(
              children: [
                // 食品名称 - 文本输入
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.text,
                    title: '食品名称',
                    hint: '请输入食品名称',
                    isRequire: true,
                    error: controller.formErrors['foodName'] ?? '',
                    controller:
                        TextEditingController(
                            text: controller.form['foodName'] ?? '',
                          )
                          ..selection = TextSelection.fromPosition(
                            TextPosition(
                              offset:
                                  (controller.form['foodName'] ?? '').length,
                            ),
                          ),
                    onChanged: (v) {
                      controller.form['foodName'] = v;
                      controller.formErrors.remove('foodName');
                    },
                  ),
                ),
                // 生产厂家 - 文本输入
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.text,
                    title: '生产厂家',
                    hint: '请输入生产厂家',
                    isRequire: true,
                    error: controller.formErrors['manufacturer'] ?? '',
                    controller:
                        TextEditingController(
                            text: controller.form['manufacturer'] ?? '',
                          )
                          ..selection = TextSelection.fromPosition(
                            TextPosition(
                              offset: (controller.form['manufacturer'] ?? '')
                                  .length,
                            ),
                          ),
                    onChanged: (v) {
                      controller.form['manufacturer'] = v;
                      controller.formErrors.remove('manufacturer');
                    },
                  ),
                ),
                // 生产批次 - 文本输入
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.text,
                    title: '生产批次',
                    hint: '请输入生产批次',
                    isRequire: true,
                    error: controller.formErrors['batchNumber'] ?? '',
                    controller:
                        TextEditingController(
                            text: controller.form['batchNumber'] ?? '',
                          )
                          ..selection = TextSelection.fromPosition(
                            TextPosition(
                              offset:
                                  (controller.form['batchNumber'] ?? '').length,
                            ),
                          ),
                    onChanged: (v) {
                      controller.form['batchNumber'] = v;
                      controller.formErrors.remove('batchNumber');
                    },
                  ),
                ),
                // 生产日期 - 文本选择
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.textSelect,
                    title: '生产日期',
                    hint: '请选择生产日期',
                    isRequire: true,
                    isEdit: true,
                    error: controller.formErrors['createdAt'] ?? '',
                    value: controller.form['createdAt'],
                    onTap: () {
                      controller.selectDate(context, 'createdAt');
                      controller.formErrors.remove('createdAt');
                    },
                  ),
                ),
                // 类别 - 文本选择
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.textSelect,
                    title: '类别',
                    hint: '请选择类别',
                    isRequire: true,
                    isEdit: true,
                    error: controller.formErrors['category'] ?? '',
                    value: controller.categoryOptions.firstWhereOrNull(
                      (opt) =>
                          opt['value'].toString() ==
                          controller.form['category']?.toString(),
                    )?['label'],
                    onTap: () {
                      controller.selectCategory(context);
                      controller.formErrors.remove('category');
                    },
                  ),
                ),
                // 食品来源 - 文本选择
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.textSelect,
                    title: '食品来源',
                    hint: '请选择食品来源',
                    isRequire: true,
                    isEdit: true,
                    error: controller.formErrors['source'] ?? '',
                    value: controller.sourceOptions.firstWhereOrNull(
                      (opt) =>
                          opt['value'].toString() ==
                          controller.form['source']?.toString(),
                    )?['label'],
                    onTap: () {
                      controller.selectSource(context);
                      controller.formErrors.remove('source');
                    },
                  ),
                ),
                // 供应商 - 文本选择
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.textSelect,
                    title: '供应商',
                    hint: controller.getSupplierHint(),
                    isRequire: controller.isSupplierSourceSelected(),
                    isEdit: !controller.isSupplierDisabled.value,
                    error: controller.formErrors['supplier'] ?? '',
                    backgroundColor: controller.isSupplierDisabled.value
                        ? const Color(0xFFF5F5F5)
                        : null,
                    value:
                        controller.form['supplierName']?.toString().isEmpty ??
                            true
                        ? null
                        : controller.form['supplierName'],
                    onTap: () {
                      controller.openSupplierSelector();
                      controller.formErrors.remove('supplier');
                    },
                  ),
                ),
                // 过期日期 - 文本选择
                CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '过期日期',
                  hint: '请选择过期日期',
                  isRequire: false,
                  isEdit: true,
                  value: controller.form['expiresAt'],
                  onTap: () => controller.selectDate(context, 'expiresAt'),
                ),
                // 规格 - 文本输入
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '规格',
                  hint: '请输入规格',
                  isRequire: false,
                  controller:
                      TextEditingController(
                          text: controller.form['specifications'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset: (controller.form['specifications'] ?? '')
                                .length,
                          ),
                        ),
                  onChanged: (v) => controller.form['specifications'] = v,
                ),
                // 检验报告编号 - 文本输入
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.text,
                    title: '检验报告编号',
                    hint: '请输入检验报告编号',
                    isRequire: controller.isMeatCategory.value,
                    error: controller.formErrors['inspectionReportNo'] ?? '',
                    controller:
                        TextEditingController(
                            text: controller.form['inspectionReportNo'] ?? '',
                          )
                          ..selection = TextSelection.fromPosition(
                            TextPosition(
                              offset:
                                  (controller.form['inspectionReportNo'] ?? '')
                                      .length,
                            ),
                          ),
                    onChanged: (v) {
                      controller.form['inspectionReportNo'] = v;
                      controller.formErrors.remove('inspectionReportNo');
                    },
                  ),
                ),
                // 是否清真 - 横向单选
                CommonFormItem(
                  type: CommonFormItemType.radio,
                  title: '是否清真',
                  isRequire: false,
                  value: controller.halalOptions.firstWhereOrNull(
                    (opt) => opt['value'] == controller.form['isHalalUi'],
                  )?['label'],
                  options: controller.halalOptions
                      .map((opt) => opt['label'] as String)
                      .toList(),
                  onRadioChanged: (oldValue, newValue) {
                    if (newValue != null) {
                      final selectedOption = controller.halalOptions
                          .firstWhereOrNull((opt) => opt['label'] == newValue);
                      if (selectedOption != null) {
                        controller.form['isHalalUi'] = selectedOption['value'];
                      }
                    }
                  },
                ),
                // 配料表 - 多行文本输入
                CommonFormItem(
                  type: CommonFormItemType.textBlock,
                  title: '配料表',
                  hint: '请输入配料表',
                  isRequire: false,
                  maxCharCount: 500,
                  controller:
                      TextEditingController(
                          text: controller.form['ingredients'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset:
                                (controller.form['ingredients'] ?? '').length,
                          ),
                        ),
                  onChanged: (v) => controller.form['ingredients'] = v,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCooperativeEnterprises(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 使用 SectionTitle 组件
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '合作企业', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: Column(
              children: [
                Obx(() {
                  if (controller.cooperativeEnterprises.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(AppConstants.spacingLarge),
                      child: Text(
                        '暂无合作企业',
                        style: TextStyle(color: Color(0xFF999999)),
                      ),
                    );
                  }
                  return Column(
                    children: controller.cooperativeEnterprises
                        .map(
                          (e) => Container(
                            margin: const EdgeInsets.only(
                              bottom: AppConstants.spacingSmall,
                            ),
                            padding: const EdgeInsets.all(
                              AppConstants.spacingMedium,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusSmall - 2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(e['name'] ?? '')),
                                GestureDetector(
                                  onTap: () =>
                                      controller.removeCooperativeEnterprise(
                                        (e['id'] as num).toInt(),
                                      ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: Color(0xFFFF4D4F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  );
                }),
                const SizedBox(height: AppConstants.spacingMedium),
                GestureDetector(
                  onTap: () => controller.openEnterpriseSelector(),
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.spacingMedium),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF3C6FD1)),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall - 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add,
                          size: 18,
                          color: Color(0xFF3C6FD1),
                        ),
                        const SizedBox(width: AppConstants.spacingSmall),
                        const Text(
                          '添加合作企业',
                          style: TextStyle(color: Color(0xFF3C6FD1)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileUpload() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 使用 SectionTitle 组件
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '文件上传', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => _buildUploadItem(
                    '检验报告',
                    controller.isMeatCategory.value,
                    controller.uploadInspectionReport,
                    controller.form['inspectionReportUrl'],
                    errorText: controller.formErrors['inspectionReport'],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLarge),
                _buildUploadItem(
                  '附件',
                  false,
                  controller.uploadAttachments,
                  null,
                  isMultiple: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadItem(
    String label,
    bool required,
    VoidCallback onTap,
    String? imageUrl, {
    bool isMultiple = false,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (required)
              const Text('*', style: TextStyle(color: Color(0xFFFF4D4F))),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: AppConstants.spacingSmall),
        GestureDetector(
          onTap: () {
            onTap();
            if (errorText != null) {
              controller.formErrors.remove('inspectionReport');
            }
          },
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFD8D8D8)),
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              color: const Color(0xFFFAFAFA),
            ),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusSmall,
                    ),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => _buildPlaceholder(),
                    ),
                  )
                : _buildPlaceholder(),
          ),
        ),
        const SizedBox(height: AppConstants.spacingXSmall),
        const Text(
          '仅支持图片格式（JPG、PNG等），单个文件不超过10MB',
          style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
        ),
        // 错误提示
        if (errorText != null && errorText.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                size: 14,
                color: Color(0xFFFA3F3F),
              ),
              const SizedBox(width: 4),
              Text(
                errorText,
                style: const TextStyle(fontSize: 12, color: Color(0xFFFA3F3F)),
              ),
            ],
          ),
        ],
        if (isMultiple) ...[
          const SizedBox(height: AppConstants.spacingSmall),
          Obx(
            () => Wrap(
              spacing: AppConstants.spacingSmall,
              runSpacing: AppConstants.spacingSmall,
              children: controller.attachments.asMap().entries.map((entry) {
                return Stack(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSmall - 2,
                        ),
                        color: const Color(0xFFF5F5F5),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSmall - 2,
                        ),
                        child: Image.network(
                          entry.value['fileUrl'] ?? '',
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(Icons.image),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => controller.removeAttachment(entry.key),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.red,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          '+',
          style: TextStyle(fontSize: 32, color: Color(0xFF999999)),
        ),
        const Text(
          '上传',
          style: TextStyle(fontSize: 12, color: Color(0xFF666666)),
        ),
      ],
    );
  }
}
