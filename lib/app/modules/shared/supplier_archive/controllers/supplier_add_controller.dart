import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/validator_util.dart';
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

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    minDate = DateTime(now.year - 50, 1, 1);
    maxDate = DateTime(now.year + 50, 12, 31);

    final args = Get.arguments;
    if (args != null && args is int) {
      isEdit.value = true;
      supplierId = args;
      _loadSupplierDetail(args);
    }
  }

  Future<void> _loadSupplierDetail(int id) async {
    try {
      final supplier = await _repository.getSupplierDetail(id);
      form['name'] = supplier.name;
      form['creditCode'] = supplier.creditCode ?? '';
      form['legalPersonName'] = supplier.legalPersonName ?? '';
      form['contactNumber'] = supplier.contactNumber ?? '';
      form['businessAddress'] = supplier.businessAddress ?? '';

      if (supplier.establishedAt != null &&
          supplier.establishedAt!.isNotEmpty) {
        final date = DateTime.tryParse(supplier.establishedAt!);
        if (date != null) {
          form['establishedAt'] = CommonDatePicker.formatDate(date);
        }
      }

      // 加载证件信息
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

          // 通知证件上传组件更新
          certificateUploadKey.currentState?.setState(() {});
        }
      }
    } catch (e) {
      print('加载供应商详情失败: $e');
      BrnToast.show('加载供应商详情失败', Get.context!);
    }
  }

  /// 处理 OCR 识别结果
  void handleOcrResult(Map<String, dynamic> ocrData) {
    print('========== Controller 收到 OCR 数据 ==========');
    print('ocrData: $ocrData');
    print('当前表单数据: $form');

    if (ocrData['companyName'] != null &&
        ocrData['companyName'].toString().isNotEmpty) {
      form['name'] = ocrData['companyName'];
      print('✅ 回填 name: ${ocrData['companyName']}');
    }
    if (ocrData['creditCode'] != null &&
        ocrData['creditCode'].toString().isNotEmpty) {
      form['creditCode'] = ocrData['creditCode'];
      print('✅ 回填 creditCode: ${ocrData['creditCode']}');
    }
    if (ocrData['legalPerson'] != null &&
        ocrData['legalPerson'].toString().isNotEmpty) {
      form['legalPersonName'] = ocrData['legalPerson'];
      print('✅ 回填 legalPersonName: ${ocrData['legalPerson']}');
    }
    if (ocrData['businessAddress'] != null &&
        ocrData['businessAddress'].toString().isNotEmpty) {
      form['businessAddress'] = ocrData['businessAddress'];
      print('✅ 回填 businessAddress: ${ocrData['businessAddress']}');
    } else if (ocrData['officeAddress'] != null &&
        ocrData['officeAddress'].toString().isNotEmpty) {
      form['businessAddress'] = ocrData['officeAddress'];
      print(
        '✅ 回填 businessAddress (from officeAddress): ${ocrData['officeAddress']}',
      );
    }
    if (ocrData['registrationDate'] != null &&
        ocrData['registrationDate'].toString().isNotEmpty) {
      final dateStr = ocrData['registrationDate'].toString();
      DateTime? date = DateTime.tryParse(dateStr);

      // 如果标准解析失败，尝试解析中文日期格式 "2017年06月15日"
      if (date == null) {
        final chineseDateRegex = RegExp(r'(\d{4})年(\d{1,2})月(\d{1,2})日');
        final match = chineseDateRegex.firstMatch(dateStr);
        if (match != null) {
          final year = int.parse(match.group(1)!);
          final month = int.parse(match.group(2)!);
          final day = int.parse(match.group(3)!);
          date = DateTime(year, month, day);
          print('✅ 解析中文日期格式: $dateStr -> $date');
        }
      }

      if (date != null) {
        form['establishedAt'] = CommonDatePicker.formatDate(date);
        print('✅ 回填 establishedAt: ${form['establishedAt']}');
      } else {
        print('⚠️ registrationDate 解析失败: $dateStr');
      }
    }

    print('回填后的表单数据: $form');

    // 强制刷新 UI
    form.refresh();
    print('✅ 已调用 form.refresh() 刷新 UI');
    print('==========================================');

    // 不需要再次显示 Toast,证件上传组件已经显示过了
  }

  /// 处理相机图标点击 - 拍照识别
  Future<void> handleCameraClick() async {
    try {
      // 获取证件类型列表
      final certificateTypes = await _dictController.getDictionaryOptionsMap(
        DictionaryTypes.ocrType,
      );

      if (certificateTypes.isEmpty) {
        BrnToast.show('暂无可识别的证书类型', Get.context!);
        return;
      }

      // 创建 ActionSheet 选项列表
      List<BrnCommonActionSheetItem> actions = [];

      for (var cert in certificateTypes) {
        actions.add(
          BrnCommonActionSheetItem(
            cert['label'] as String,
            actionStyle: BrnCommonActionSheetItemStyle.normal,
          ),
        );
      }

      // 使用 BrnCommonActionSheet 显示选择
      showModalBottomSheet(
        context: Get.context!,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) {
          return BrnCommonActionSheet(
            title: '选择证件类型',
            actions: actions,
            clickCallBack: (int index, BrnCommonActionSheetItem actionEle) {
              final selectedCert = certificateTypes[index];
              // 直接调用拍照上传
              certificateUploadKey.currentState?.uploadCertificateWithCamera(
                selectedCert['value'] as String,
              );
            },
          );
        },
      );
    } catch (e) {
      BrnToast.show('获取证件类型失败', Get.context!);
    }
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

    // 使用 ValidatorUtil 进行校验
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

      // 准备证书数据
      final certificatesJson = certificates.map((c) => c.toJson()).toList();

      // 从登录用户的企业信息中获取 enterpriseType，并转换为数字
      final enterpriseTypeStr =
          _authController.enterprise.value?.enterpriseType;

      print('========== 企业类型调试信息 ==========');
      print('enterprise.value: ${_authController.enterprise.value?.toJson()}');
      print('enterpriseTypeStr: $enterpriseTypeStr');

      final enterpriseType = enterpriseTypeStr != null
          ? int.tryParse(enterpriseTypeStr.toString()) ?? enterpriseTypeStr
          : null;

      print(
        '转换后的 enterpriseType: $enterpriseType (类型: ${enterpriseType.runtimeType})',
      );
      print('=====================================');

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

      print('========== 供应商模型数据 ==========');
      print('supplierModel.toJson(): ${supplierModel.toJson()}');
      print('===================================');

      if (isEdit.value) {
        await _repository.updateSupplier(supplierModel);
        print('✅ 供应商更新成功');
      } else {
        await _repository.createSupplier(supplierModel);
        print('✅ 供应商创建成功');
      }

      print('准备返回到列表页面...');

      // 先返回页面
      Get.back(result: true);

      // 然后显示提示
      BrnToast.show(isEdit.value ? '修改成功' : '新增成功', Get.context!);

      print('已调用 Get.back(result: true)');
    } on ApiException catch (e) {
      print('❌ ApiException: ${e.message}');
      BrnToast.show('错误: ${e.message}', Get.context!);
    } catch (e) {
      print('❌ 保存供应商失败: $e');
      BrnToast.show('保存失败', Get.context!);
    } finally {
      submitting.value = false;
    }
  }
}
