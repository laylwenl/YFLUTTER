import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../core/mixins/form_validation_mixin.dart';
import '../../../../controllers/auth_controller.dart';
import '../widgets/supplier_certificate_upload.dart';

class SupplierAddController extends GetxController with FormValidationMixin {
  final SupplierRepository _repository = SupplierRepository();
  final AuthController _authController = Get.find<AuthController>();

  final form = <String, dynamic>{
    'name': '',
    'creditCode': '',
    'legalPersonName': '',
    'contactNumber': '',
    'establishedAt': null,
    'businessAddress': '',
    'enterpriseType': null,
  }.obs;

  final isEdit = false.obs;
  final submitting = false.obs;
  final certificates = <CertificateInfo>[].obs;

  late DateTime minDate;
  late DateTime maxDate;
  int? supplierId;

  final certificateUploadKey = GlobalKey<SupplierCertificateUploadState>();

  late final TextEditingController nameController;
  late final TextEditingController creditCodeController;
  late final TextEditingController legalPersonNameController;
  late final TextEditingController contactNumberController;
  late final TextEditingController businessAddressController;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    minDate = DateTime(now.year - 50, 1, 1);
    maxDate = DateTime(now.year + 50, 12, 31);

    nameController = TextEditingController();
    creditCodeController = TextEditingController();
    legalPersonNameController = TextEditingController();
    contactNumberController = TextEditingController();
    businessAddressController = TextEditingController();

    // 限制统一社会信用代码最多18位
    creditCodeController.addListener(() {
      if (creditCodeController.text.length > 18) {
        creditCodeController.text = creditCodeController.text.substring(0, 18);
        creditCodeController.selection = TextSelection.fromPosition(
          TextPosition(offset: creditCodeController.text.length),
        );
      }
    });

    // 添加字段校验
    addFieldValidation(
      'name',
      nameController,
      FormValidators.required(() => nameController.text, fieldName: '供应商名称'),
    );

    addFieldValidation(
      'creditCode',
      creditCodeController,
      FormValidators.creditCode(creditCodeController),
    );

    addFieldValidation(
      'legalPersonName',
      legalPersonNameController,
      FormValidators.required(
        () => legalPersonNameController.text,
        fieldName: '联系人',
      ),
    );

    addFieldValidation(
      'contactNumber',
      contactNumberController,
      FormValidators.phone(contactNumberController),
    );

    addFieldValidation(
      'businessAddress',
      businessAddressController,
      FormValidators.required(
        () => businessAddressController.text,
        fieldName: '地址',
      ),
    );

    // 自动设置企业类型
    final enterpriseTypeStr = _authController.enterprise.value?.enterpriseType;
    if (enterpriseTypeStr != null && enterpriseTypeStr.isNotEmpty) {
      form['enterpriseType'] =
          int.tryParse(enterpriseTypeStr.toString()) ??
          (enterpriseTypeStr is int ? enterpriseTypeStr : null);
    }

    final args = Get.arguments;
    if (args != null && args is int) {
      isEdit.value = true;
      supplierId = args;
      _loadSupplierDetail(args);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    creditCodeController.dispose();
    legalPersonNameController.dispose();
    contactNumberController.dispose();
    businessAddressController.dispose();
    super.onClose();
  }

  Future<void> _loadSupplierDetail(int id) async {
    try {
      final supplier = await _repository.getSupplierDetail(id);

      nameController.text = supplier.name;
      creditCodeController.text = supplier.creditCode ?? '';
      legalPersonNameController.text = supplier.legalPersonName ?? '';
      contactNumberController.text = supplier.contactNumber ?? '';
      businessAddressController.text = supplier.businessAddress ?? '';

      if (supplier.establishedAt != null &&
          supplier.establishedAt!.isNotEmpty) {
        final date = DateTime.tryParse(supplier.establishedAt!);
        if (date != null) {
          form['establishedAt'] = CommonDatePicker.formatDate(date);
        }
      }

      if (supplier.enterpriseType != null) {
        form['enterpriseType'] =
            int.tryParse(supplier.enterpriseType.toString()) ??
            (supplier.enterpriseType is int ? supplier.enterpriseType : null);
      }

      if (supplier.certificates != null) {
        final certList = supplier.certificates;
        if (certList is List) {
          final loadedCerts = certList
              .map(
                (cert) =>
                    CertificateInfo.fromJson(cert as Map<String, dynamic>),
              )
              .toList();
          certificates.value = loadedCerts;
        }
      }
    } catch (e) {
      BrnToast.show('加载供应商详情失败', Get.context!);
      Get.back();
    }
  }

  void _updateControllerText(TextEditingController controller, String text) {
    if (controller.text != text) {
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  void handleOcrResult(Map<String, dynamic> ocrData) {
    if (ocrData['companyName'] != null &&
        ocrData['companyName'].toString().isNotEmpty) {
      _updateControllerText(nameController, ocrData['companyName'].toString());
    }
    if (ocrData['creditCode'] != null &&
        ocrData['creditCode'].toString().isNotEmpty) {
      _updateControllerText(
        creditCodeController,
        ocrData['creditCode'].toString(),
      );
    }
    if (ocrData['legalPerson'] != null &&
        ocrData['legalPerson'].toString().isNotEmpty) {
      _updateControllerText(
        legalPersonNameController,
        ocrData['legalPerson'].toString(),
      );
    }
    if (ocrData['businessAddress'] != null &&
        ocrData['businessAddress'].toString().isNotEmpty) {
      _updateControllerText(
        businessAddressController,
        ocrData['businessAddress'].toString(),
      );
    }
    if (ocrData['registrationDate'] != null &&
        ocrData['registrationDate'].toString().isNotEmpty) {
      final dateStr = ocrData['registrationDate'].toString();
      DateTime? date = DateTime.tryParse(dateStr);

      if (date == null) {
        final chineseDateRegex = RegExp(r'(\d{4})年(\d{1,2})月(\d{1,2})日');
        final match = chineseDateRegex.firstMatch(dateStr);
        if (match != null) {
          final year = int.parse(match.group(1)!);
          final month = int.parse(match.group(2)!);
          final day = int.parse(match.group(3)!);
          date = DateTime(year, month, day);
        }
      }

      if (date != null) {
        form['establishedAt'] = CommonDatePicker.formatDate(date);
      }
    }
  }

  Future<void> handleCameraClick() async {
    const defaultCertType = 'business-license';

    final actions = [
      BrnCommonActionSheetItem(
        '从相册选择',
        actionStyle: BrnCommonActionSheetItemStyle.normal,
      ),
      BrnCommonActionSheetItem(
        '拍照',
        actionStyle: BrnCommonActionSheetItemStyle.normal,
      ),
    ];

    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return BrnCommonActionSheet(
          title: '营业执照',
          actions: actions,
          clickCallBack: (int index, BrnCommonActionSheetItem actionEle) {
            if (index == 0) {
              certificateUploadKey.currentState?.uploadCertificateFromGallery(
                defaultCertType,
              );
            } else if (index == 1) {
              certificateUploadKey.currentState?.uploadCertificateWithCamera(
                defaultCertType,
              );
            }
          },
        );
      },
    );
  }

  void onCertificatesChanged(List<CertificateInfo> newCertificates) {
    certificates.value = newCertificates;
  }

  Future<void> selectDate(BuildContext context, String field) async {
    CommonDatePicker.showDatePicker(
      context: context,
      initialDate: CommonDatePicker.parseDate(form[field]) ?? DateTime.now(),
      minDate: minDate,
      maxDate: maxDate,
      onConfirm: (selectedDate) {
        form[field] = CommonDatePicker.formatDate(selectedDate);
        // 触发成立日期字段校验
        validateField('establishedAt');
      },
    );
  }

  Future<void> handleSubmit() async {
    // 校验所有字段
    if (!validateAllFields()) {
      ToastUtil.warning('请检查表单填写');
      return;
    }

    // 校验成立日期
    if (form['establishedAt'] == null) {
      setFieldError('establishedAt', '请选择成立日期');
      ToastUtil.warning('请选择成立日期');
      return;
    }

    try {
      submitting.value = true;

      // 从 TextEditingController 中获取最新的值
      final name = nameController.text.trim();
      final creditCode = creditCodeController.text.trim();
      final legalPersonName = legalPersonNameController.text.trim();
      final contactNumber = contactNumberController.text.trim();
      final businessAddress = businessAddressController.text.trim();

      final certificatesJson = certificates.map((c) => c.toJson()).toList();
      final enterpriseType = form['enterpriseType'] as int?;

      if (enterpriseType == null) {
        throw Exception('无法获取企业类型信息，请重新登录');
      }

      final supplierModel = SupplierModel(
        id: isEdit.value ? supplierId : null,
        name: name,
        creditCode: creditCode,
        legalPersonName: legalPersonName,
        contactNumber: contactNumber,
        establishedAt: form['establishedAt'],
        businessAddress: businessAddress,
        enterpriseType: enterpriseType,
        certificates: certificatesJson.isNotEmpty ? certificatesJson : null,
      );

      if (isEdit.value) {
        await _repository.updateSupplier(supplierModel);
      } else {
        await _repository.createSupplier(supplierModel);
      }

      submitting.value = false;

      await ToastUtil.successAndBack(isEdit.value ? '供应商信息更新成功' : '供应商信息新增成功');
    } on ApiException catch (e) {
      submitting.value = false;
      ToastUtil.error(e.message);
    } catch (e) {
      submitting.value = false;
      ToastUtil.error(e.toString().replaceAll('Exception: ', ''));
    }
  }

  void setFieldError(String fieldName, String error) {
    fieldErrors[fieldName]?.value = error;
  }
}
