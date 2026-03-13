import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/validator_util.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../controllers/auth_controller.dart';
import '../widgets/supplier_certificate_upload.dart';
import '../../../dictionary/index.dart';

class SupplierAddController extends GetxController {
  final SupplierRepository _repository = SupplierRepository();
  final DictionaryController _dictController = Get.find<DictionaryController>();
  final AuthController _authController = Get.find<AuthController>();

  final form = <String, dynamic>{
    'name': '',
    'creditCode': '',
    'legalPersonName': '',
    'contactNumber': '',
    'establishedAt': null,
    'businessAddress': '',
    'enterpriseType': null, // 企业类型：2-供应商，3-餐饮企业
  }.obs;

  final formErrors = <String, String>{}.obs;
  final isEdit = false.obs;
  final submitting = false.obs;
  final certificates = <CertificateInfo>[].obs;

  late DateTime minDate;
  late DateTime maxDate;
  int? supplierId;

  // 证件上传组件的 GlobalKey
  final certificateUploadKey = GlobalKey<SupplierCertificateUploadState>();

  // 创建持久的 TextEditingController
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

    // 初始化 TextEditingController
    nameController = TextEditingController();
    creditCodeController = TextEditingController();
    legalPersonNameController = TextEditingController();
    contactNumberController = TextEditingController();
    businessAddressController = TextEditingController();

    // 监听 controller 变化并更新 form
    nameController.addListener(() {
      form['name'] = nameController.text;
      formErrors.remove('name');
    });
    creditCodeController.addListener(() {
      form['creditCode'] = creditCodeController.text;
      formErrors.remove('creditCode');
    });
    legalPersonNameController.addListener(() {
      form['legalPersonName'] = legalPersonNameController.text;
      formErrors.remove('legalPersonName');
    });
    contactNumberController.addListener(() {
      form['contactNumber'] = contactNumberController.text;
      formErrors.remove('contactNumber');
    });
    businessAddressController.addListener(() {
      form['businessAddress'] = businessAddressController.text;
      formErrors.remove('businessAddress');
    });

    // 自动设置企业类型（从当前登录用户的企业信息中获取）
    final enterpriseTypeStr = _authController.enterprise.value?.enterpriseType;
    if (enterpriseTypeStr != null && enterpriseTypeStr.isNotEmpty) {
      form['enterpriseType'] = int.tryParse(enterpriseTypeStr.toString()) ??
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
    // 释放 TextEditingController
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

      // 设置企业类型
      if (supplier.enterpriseType != null) {
        form['enterpriseType'] = int.tryParse(supplier.enterpriseType.toString()) ??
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

  /// 更新 TextEditingController 的值（用于 OCR 识别结果）
  void _updateControllerText(TextEditingController controller, String text) {
    if (controller.text != text) {
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  /// 处理 OCR 识别结果
  void handleOcrResult(Map<String, dynamic> ocrData) {
    if (ocrData['companyName'] != null &&
        ocrData['companyName'].toString().isNotEmpty) {
      _updateControllerText(nameController, ocrData['companyName'].toString());
    }
    if (ocrData['creditCode'] != null &&
        ocrData['creditCode'].toString().isNotEmpty) {
      _updateControllerText(creditCodeController, ocrData['creditCode'].toString());
    }
    if (ocrData['legalPerson'] != null &&
        ocrData['legalPerson'].toString().isNotEmpty) {
      _updateControllerText(legalPersonNameController, ocrData['legalPerson'].toString());
    }
    if (ocrData['businessAddress'] != null &&
        ocrData['businessAddress'].toString().isNotEmpty) {
      _updateControllerText(businessAddressController, ocrData['businessAddress'].toString());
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

  /// 处理相机图标点击 - 拍照识别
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

  /// 证件列表变化回调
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
      },
    );
  }

  Future<void> handleSubmit() async {
    formErrors.clear();

    bool hasError = false;

    final nameError = ValidatorUtil.validateRequired(
      form['name'],
      fieldName: '供应商名称',
    );
    if (nameError != null) {
      formErrors['name'] = nameError;
      hasError = true;
    }

    final creditCodeError = ValidatorUtil.validateCreditCode(
      form['creditCode'],
    );
    if (creditCodeError != null) {
      formErrors['creditCode'] = creditCodeError;
      hasError = true;
    }

    final legalPersonError = ValidatorUtil.validateRequired(
      form['legalPersonName'],
      fieldName: '法人姓名',
    );
    if (legalPersonError != null) {
      formErrors['legalPersonName'] = legalPersonError;
      hasError = true;
    }

    final contactNumberError = ValidatorUtil.validatePhone(
      form['contactNumber'],
    );
    if (contactNumberError != null) {
      formErrors['contactNumber'] = contactNumberError;
      hasError = true;
    }

    if (form['establishedAt'] == null) {
      formErrors['establishedAt'] = '请选择成立日期';
      hasError = true;
    }

    final addressError = ValidatorUtil.validateRequired(
      form['businessAddress'],
      fieldName: '经营地址',
    );
    if (addressError != null) {
      formErrors['businessAddress'] = addressError;
      hasError = true;
    }

    if (hasError) {
      BrnToast.show('请填写完整的表单信息', Get.context!);
      return;
    }

    try {
      submitting.value = true;

      final certificatesJson = certificates.map((c) => c.toJson()).toList();

      final enterpriseType = form['enterpriseType'] as int?;

      if (enterpriseType == null) {
        throw Exception('无法获取企业类型信息，请重新登录');
      }

      final supplierModel = SupplierModel(
        id: isEdit.value ? supplierId : null,
        name: form['name'] ?? '',
        creditCode: form['creditCode'] ?? '',
        legalPersonName: form['legalPersonName'] ?? '',
        contactNumber: form['contactNumber'] ?? '',
        establishedAt: form['establishedAt'],
        businessAddress: form['businessAddress'] ?? '',
        enterpriseType: enterpriseType,
        certificates: certificatesJson.isNotEmpty ? certificatesJson : null,
      );

      if (isEdit.value) {
        await _repository.updateSupplier(supplierModel);
      } else {
        await _repository.createSupplier(supplierModel);
      }

      submitting.value = false;

      await ToastUtil.successAndBack(
        isEdit.value ? '供应商信息更新成功' : '供应商信息新增成功',
      );
    } on ApiException catch (e) {
      submitting.value = false;
      ToastUtil.error('错误: ${e.message}');
    } catch (e) {
      submitting.value = false;
      ToastUtil.error(e.toString().replaceAll('Exception: ', ''));
    }
  }
}
