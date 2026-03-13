import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/purchase_add_controller.dart';

/// 进货台账新增/修改页面
class PurchaseAddView extends GetView<PurchaseAddController> {
  const PurchaseAddView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        titleWidget: Obx(
          () => Text(controller.isEdit.value ? '修改进货台账' : '新增进货台账'),
        ),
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
                  _buildFoodInfoSection(context),
                  const SizedBox(height: AppConstants.spacingMedium),
                  _buildSupplierInfoSection(context),
                  const SizedBox(height: AppConstants.spacingMedium),
                  _buildPurchaseInfoSection(context),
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
                  title: controller.isEdit.value ? '保存修改' : '保存进货台账',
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

  /// 食品信息区域
  Widget _buildFoodInfoSection(BuildContext context) {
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
            child: SectionTitle(title: '食品信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Obx(
            () => Column(
              children: [
                // 食品名称
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.textSelect,
                    title: '食品名称',
                    hint: '请选择食品',
                    isRequire: true,
                    isEdit: !controller.isFromFoodPage.value,
                    error: controller.formErrors['foodId'] ?? '',
                    value: controller.form['foodName'],
                    backgroundColor: controller.isFromFoodPage.value
                        ? const Color(0xFFF5F5F5)
                        : null,
                    onTap: () {
                      controller.openFoodSelector();
                      controller.formErrors.remove('foodId');
                    },
                  ),
                ),
                // 食品编码
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '食品编码',
                  hint: controller.form['foodId'] != null ? '暂无' : '选择食品后自动填充',
                  isRequire: false,
                  isEdit: false,
                  controller: TextEditingController(
                    text: controller.form['foodCode'] ?? '',
                  ),
                  backgroundColor: const Color(0xFFF5F5F5),
                ),
                // 规格型号
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '规格型号',
                  hint: controller.form['foodId'] != null ? '暂无' : '选择食品后自动填充',
                  isRequire: false,
                  isEdit: false,
                  controller: TextEditingController(
                    text: controller.form['specification'] ?? '',
                  ),
                  backgroundColor: const Color(0xFFF5F5F5),
                ),
                // 生产厂家
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '生产厂家',
                  hint: controller.form['foodId'] != null ? '暂无' : '选择食品后自动填充',
                  isRequire: false,
                  isEdit: false,
                  controller: TextEditingController(
                    text: controller.form['manufacturer'] ?? '',
                  ),
                  backgroundColor: const Color(0xFFF5F5F5),
                ),
                // 生产批号
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '生产批号',
                  hint: controller.form['foodId'] != null ? '暂无' : '选择食品后自动填充',
                  isRequire: false,
                  isEdit: false,
                  controller: TextEditingController(
                    text: controller.form['batchNumber'] ?? '',
                  ),
                  backgroundColor: const Color(0xFFF5F5F5),
                ),
                // 生产日期
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '生产日期',
                  hint: controller.form['foodId'] != null ? '暂无' : '选择食品后自动填充',
                  isRequire: false,
                  isEdit: false,
                  controller: TextEditingController(
                    text: controller.form['productionDate'] ?? '',
                  ),
                  backgroundColor: const Color(0xFFF5F5F5),
                ),
                // 保质期至
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '保质期至',
                  hint: controller.form['foodId'] != null ? '暂无' : '选择食品后自动填充',
                  isRequire: false,
                  isEdit: false,
                  controller: TextEditingController(
                    text: controller.form['expiryDate'] ?? '',
                  ),
                  backgroundColor: const Color(0xFFF5F5F5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 供应商信息区域
  Widget _buildSupplierInfoSection(BuildContext context) {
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
            child: SectionTitle(title: '供应商信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Obx(
            () => Column(
              children: [
                // 供应商名称
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.textSelect,
                    title: '供应商名称',
                    hint: controller.getSupplierHint(),
                    isRequire: false,
                    isEdit: !controller.isSupplierDisabled.value,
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
                    },
                  ),
                ),
                // 供应商电话
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '供应商电话',
                  hint: controller.isSelfProduced.value ? '自产食品' : '选择供应商后自动填充',
                  isRequire: false,
                  isEdit: false,
                  controller: TextEditingController(
                    text: controller.form['supplierPhone'] ?? '',
                  ),
                  backgroundColor: const Color(0xFFF5F5F5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 进货台账信息区域
  Widget _buildPurchaseInfoSection(BuildContext context) {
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
            child: SectionTitle(title: '进货台账信息', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Obx(
            () => Column(
              children: [
                // 采购日期
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.textSelect,
                    title: '采购日期',
                    hint: '请选择采购日期',
                    isRequire: true,
                    isEdit: true,
                    error: controller.formErrors['purchaseDate'] ?? '',
                    value: controller.form['purchaseDate'],
                    onTap: () {
                      controller.selectPurchaseDate(context);
                    },
                  ),
                ),
                // 采购数量
                Obx(
                  () => CommonFormItem(
                    type: CommonFormItemType.text,
                    title: '采购数量',
                    hint: '请输入采购数量',
                    isRequire: true,
                    error: controller.formErrors['quantity'] ?? '',
                    controller:
                        TextEditingController(
                            text: controller.form['quantity']?.toString() ?? '',
                          )
                          ..selection = TextSelection.fromPosition(
                            TextPosition(
                              offset:
                                  (controller.form['quantity']?.toString() ??
                                          '')
                                      .length,
                            ),
                          ),
                    onChanged: (v) {
                      controller.form['quantity'] = v;
                      controller.formErrors.remove('quantity');
                    },
                  ),
                ),
                // 单位
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '单位',
                  hint: '请输入单位',
                  isRequire: false,
                  controller:
                      TextEditingController(text: controller.form['unit'] ?? '')
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset: (controller.form['unit'] ?? '').length,
                          ),
                        ),
                  onChanged: (v) => controller.form['unit'] = v,
                ),
                // 验收结果
                CommonFormItem(
                  type: CommonFormItemType.radio,
                  title: '验收结果',
                  isRequire: false,
                  value: controller.acceptResultOptions.firstWhereOrNull(
                    (opt) =>
                        opt['value'].toString() ==
                        controller.form['inspectionResult']?.toString(),
                  )?['label'],
                  options: controller.acceptResultOptions
                      .map((opt) => opt['label'] as String)
                      .toList(),
                  onRadioChanged: (oldValue, newValue) {
                    if (newValue != null) {
                      final selectedOption = controller.acceptResultOptions
                          .firstWhereOrNull((opt) => opt['label'] == newValue);
                      if (selectedOption != null) {
                        controller.form['inspectionResult'] =
                            selectedOption['value'];
                      }
                    }
                  },
                ),
                // 采购凭证类型
                CommonFormItem(
                  type: CommonFormItemType.textSelect,
                  title: '采购凭证类型',
                  hint: '请选择采购凭证类型',
                  isRequire: false,
                  isEdit: true,
                  value: controller.voucherTypeOptions.firstWhereOrNull(
                    (opt) =>
                        opt['value'].toString() ==
                        controller.form['voucherType']?.toString(),
                  )?['label'],
                  onTap: () => controller.selectVoucherType(context),
                ),
                // 采购凭证编号
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '采购凭证编号',
                  hint: '请输入采购凭证编号',
                  isRequire: false,
                  controller:
                      TextEditingController(
                          text: controller.form['voucherNumber'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset:
                                (controller.form['voucherNumber'] ?? '').length,
                          ),
                        ),
                  onChanged: (v) => controller.form['voucherNumber'] = v,
                ),
                // 验收人
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '验收人',
                  hint: '请输入验收人',
                  isRequire: false,
                  controller:
                      TextEditingController(
                          text: controller.form['inspector'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset: (controller.form['inspector'] ?? '').length,
                          ),
                        ),
                  onChanged: (v) => controller.form['inspector'] = v,
                ),
                // 存储条件
                CommonFormItem(
                  type: CommonFormItemType.text,
                  title: '存储条件',
                  hint: '请输入存储条件',
                  isRequire: false,
                  controller:
                      TextEditingController(
                          text: controller.form['storageConditions'] ?? '',
                        )
                        ..selection = TextSelection.fromPosition(
                          TextPosition(
                            offset: (controller.form['storageConditions'] ?? '')
                                .length,
                          ),
                        ),
                  onChanged: (v) => controller.form['storageConditions'] = v,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 文件上传区域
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
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '相关图片', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: controller.uploadAttachments,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD8D8D8)),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall,
                      ),
                      color: const Color(0xFFFAFAFA),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '+',
                          style: TextStyle(
                            fontSize: 32,
                            color: Color(0xFF999999),
                          ),
                        ),
                        const Text(
                          '上传图片',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF666666),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXSmall),
                const Text(
                  '支持批量上传,最多上传8张图片,支持jpg、jpeg、png格式',
                  style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
                ),
                const SizedBox(height: AppConstants.spacingSmall),
                Obx(
                  () => Wrap(
                    spacing: AppConstants.spacingSmall,
                    runSpacing: AppConstants.spacingSmall,
                    children: controller.attachments.asMap().entries.map((
                      entry,
                    ) {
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
                                errorBuilder: (c, e, s) =>
                                    const Icon(Icons.image),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () =>
                                  controller.removeAttachment(entry.key),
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
            ),
          ),
        ],
      ),
    );
  }
}
