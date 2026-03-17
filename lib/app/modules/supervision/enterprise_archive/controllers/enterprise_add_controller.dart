import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../../../../data/repositories/enterprise_repository.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/mixins/form_validation_mixin.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../routes/app_pages.dart';
import '../../../dictionary/index.dart';
import '../widgets/enterprise_certificate_upload.dart';

class EnterpriseAddController extends GetxController with FormValidationMixin {
  final EnterpriseRepository _repository = EnterpriseRepository();
  final DictionaryController _dictController = Get.find<DictionaryController>();

  final form = <String, dynamic>{
    'name': '',
    'creditCode': '',
    'legalPersonName': '',
    'contactNumber': '',
    'establishedAt': null,
    'enterpriseCategory': '', // 默认为空字符串，不选中任何选项
    'registrationAuthority': '',
    'registerStatus': null,
    'licenseNumber': '',
    'licenseExpireDate': null,
    'foodCategory': null, // 单选模式，使用 null
    'registeredCapital': null,
    'subjectType': null,
    'riskLevel': null,
    'isHalal': null,
    'businessItems': null,
    'businessFormat': null,
    'businessAddress': '',
    'businessScope': '',
  }.obs;

  final formErrors = <String, String>{}.obs;
  final isEdit = false.obs;
  final submitting = false.obs;
  final certificates = <EnterpriseCertificateInfo>[].obs;
  final enterpriseType = '1'.obs;

  late DateTime minDate;
  late DateTime maxDate;
  int? enterpriseId;

  final certificateUploadKey = GlobalKey<EnterpriseCertificateUploadState>();

  // 创建持久的 TextEditingController
  late final TextEditingController nameController;
  late final TextEditingController creditCodeController;
  late final TextEditingController legalPersonNameController;
  late final TextEditingController contactNumberController;
  late final TextEditingController registrationAuthorityController;
  late final TextEditingController licenseNumberController;
  late final TextEditingController registeredCapitalController;
  late final TextEditingController businessAddressController;
  late final TextEditingController businessScopeController;

  final enterpriseCategoryOptions = <Map<String, dynamic>>[].obs;
  final registerStatusOptions = <Map<String, dynamic>>[].obs;
  final foodCategoryOptions = <Map<String, dynamic>>[].obs;
  final subjectTypeOptions = <Map<String, dynamic>>[].obs;
  final riskLevelOptions = <Map<String, dynamic>>[].obs;
  final isHalalOptions = <Map<String, dynamic>>[].obs;
  final circulationBusinessItemsOptions = <Map<String, dynamic>>[].obs;
  final cateringBusinessFormatOptions = <Map<String, dynamic>>[].obs;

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
    registrationAuthorityController = TextEditingController();
    licenseNumberController = TextEditingController();
    registeredCapitalController = TextEditingController();
    businessAddressController = TextEditingController();
    businessScopeController = TextEditingController();

    // 监听 controller 变化并更新 form（不触发 UI 重建）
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
    registrationAuthorityController.addListener(() {
      form['registrationAuthority'] = registrationAuthorityController.text;
    });
    licenseNumberController.addListener(() {
      form['licenseNumber'] = licenseNumberController.text;
      formErrors.remove('licenseNumber');
    });
    registeredCapitalController.addListener(() {
      form['registeredCapital'] = double.tryParse(
        registeredCapitalController.text,
      );
    });
    businessAddressController.addListener(() {
      form['businessAddress'] = businessAddressController.text;
      formErrors.remove('businessAddress');
    });
    businessScopeController.addListener(() {
      form['businessScope'] = businessScopeController.text;
    });

    // 限制统一社会信用代码最多18位
    creditCodeController.addListener(() {
      final text = creditCodeController.text;
      if (text.length > 18) {
        creditCodeController.text = text.substring(0, 18);
        creditCodeController.selection = TextSelection.fromPosition(
          TextPosition(offset: creditCodeController.text.length),
        );
      }
      // 触发实时校验
      validateField('creditCode');
    });

    // 为普通文本字段添加实时校验
    nameController.addListener(() => validateField('name'));
    legalPersonNameController.addListener(
      () => validateField('legalPersonName'),
    );
    contactNumberController.addListener(() => validateField('contactNumber'));
    licenseNumberController.addListener(() => validateField('licenseNumber'));
    businessAddressController.addListener(
      () => validateField('businessAddress'),
    );
    registrationAuthorityController.addListener(
      () => validateField('registrationAuthority'),
    );
    registeredCapitalController.addListener(
      () => validateField('registeredCapital'),
    );
    businessScopeController.addListener(() => validateField('businessScope'));

    // 添加字段校验
    addFieldValidation(
      'name',
      nameController,
      FormValidators.required(() => nameController.text, fieldName: '企业全称'),
    );

    addFieldValidation('creditCode', creditCodeController, () {
      final value = creditCodeController.text.trim();
      if (value.isEmpty) return '请输入统一社会信用代码';
      if (!RegExp(
        r'^[0-9A-HJ-NPQRTUWXY]{2}\d{6}[0-9A-HJ-NPQRTUWXY]{10}$',
      ).hasMatch(value)) {
        return '请输入正确的统一社会信用代码';
      }
      return null;
    });

    addFieldValidation(
      'legalPersonName',
      legalPersonNameController,
      FormValidators.required(
        () => legalPersonNameController.text,
        fieldName: '法定代表人',
      ),
    );

    addFieldValidation(
      'contactNumber',
      contactNumberController,
      FormValidators.phone(contactNumberController),
    );

    addFieldValidation(
      'licenseNumber',
      licenseNumberController,
      FormValidators.required(
        () => licenseNumberController.text,
        fieldName: '许可证号',
      ),
    );

    addFieldValidation(
      'businessAddress',
      businessAddressController,
      FormValidators.required(
        () => businessAddressController.text,
        fieldName: '经营地址',
      ),
    );

    // 添加选择框字段校验
    addSelectFieldValidation(
      'establishedAt',
      () => form['establishedAt'],
      FormValidators.required(() => form['establishedAt'], fieldName: '成立日期'),
    );

    addSelectFieldValidation(
      'registerStatus',
      () => form['registerStatus'],
      FormValidators.required(() => form['registerStatus'], fieldName: '登记状态'),
    );

    addSelectFieldValidation(
      'licenseExpireDate',
      () => form['licenseExpireDate'],
      FormValidators.required(
        () => form['licenseExpireDate'],
        fieldName: '许可有效期',
      ),
    );

    addSelectFieldValidation(
      'subjectType',
      () => form['subjectType'],
      FormValidators.required(() => form['subjectType'], fieldName: '主体类型'),
    );

    addSelectFieldValidation(
      'isHalal',
      () => form['isHalal'],
      FormValidators.required(() => form['isHalal'], fieldName: '是否清真'),
    );

    // 生产企业（type=1）需要校验食品类别
    // 初始化错误状态
    fieldErrors['foodCategory'] = RxnString();
    addSelectFieldValidation('foodCategory', () => form['foodCategory'], () {
      if (enterpriseType.value == '1') {
        final value = form['foodCategory'];
        // 处理 null、空字符串、空列表的情况
        if (value == null) {
          return '请选择食品类别';
        }
        final strValue = value.toString().trim();
        if (strValue.isEmpty || strValue == '[]') {
          return '请选择食品类别';
        }
      }
      return null;
    });

    // 流通企业 (type=2) 校验经营项目
    addSelectFieldValidation('businessItems', () => form['businessItems'], () {
      if (enterpriseType.value == '2') {
        final value = form['businessItems'];
        if (value == null || value.toString().trim().isEmpty) {
          return '请选择经营项目';
        }
      }
      return null;
    });

    // 餐饮企业 (type=3) 校验主体业态
    addSelectFieldValidation(
      'businessFormat',
      () => form['businessFormat'],
      () {
        if (enterpriseType.value == '3') {
          final value = form['businessFormat'];
          if (value == null || value.toString().trim().isEmpty) {
            return '请选择主体业态';
          }
        }
        return null;
      },
    );

    _loadDictionaries();

    // 从路由参数获取企业类型和编辑信息
    final args = Get.arguments;
    print('企业新增页面接收到的参数: $args');

    if (args is Map<String, dynamic>) {
      // 处理企业类型参数
      if (args['type'] != null) {
        enterpriseType.value = args['type'].toString();
        print('设置企业类型: ${enterpriseType.value}');
      }

      // 处理编辑信息
      if (args['id'] != null) {
        isEdit.value = true;
        enterpriseId = args['id'] as int;
        _loadEnterpriseDetail(enterpriseId!);
      }
    } else if (args is int) {
      // 兼容直接传递 id 的情况（编辑模式）
      isEdit.value = true;
      enterpriseId = args;
      _loadEnterpriseDetail(enterpriseId!);
    }
  }

  @override
  void onClose() {
    // 释放 TextEditingController
    nameController.dispose();
    creditCodeController.dispose();
    legalPersonNameController.dispose();
    contactNumberController.dispose();
    registrationAuthorityController.dispose();
    licenseNumberController.dispose();
    registeredCapitalController.dispose();
    businessAddressController.dispose();
    businessScopeController.dispose();
    super.onClose();
  }

  String get pageTitle {
    final type = enterpriseType.value;
    if (isEdit.value) {
      if (type == '1') return '编辑生产企业';
      if (type == '2') return '编辑流通企业';
      if (type == '3') return '编辑餐饮企业';
      return '编辑企业';
    }
    if (type == '1') return '添加生产企业';
    if (type == '2') return '添加流通企业';
    if (type == '3') return '添加餐饮企业';
    return '添加企业';
  }

  Future<void> _loadDictionaries() async {
    try {
      final results = await Future.wait([
        _dictController.getDictionaryOptionsMap(
          DictionaryTypes.enterpriseCategory,
        ),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.registerStatus),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.foodCategory),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.riskLevel),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.isHalal),
        _dictController.getDictionaryOptionsMap(
          DictionaryTypes.circulationBusinessItems,
        ),
        _dictController.getDictionaryOptionsMap(
          DictionaryTypes.cateringBusinessFormat,
        ),
      ]);

      enterpriseCategoryOptions.value = results[0];
      registerStatusOptions.value = results[1];
      foodCategoryOptions.value = results[2];
      riskLevelOptions.value = results[3];
      isHalalOptions.value = results[4];
      circulationBusinessItemsOptions.value = results[5];
      cateringBusinessFormatOptions.value = results[6];

      if (!isEdit.value) {
        if (registerStatusOptions.isNotEmpty) {
          form['registerStatus'] = registerStatusOptions[0]['value'];
        }
        if (riskLevelOptions.isNotEmpty) {
          // 默认选中 D 级
          final dOption = riskLevelOptions.firstWhereOrNull(
            (opt) => opt['label'] == 'D' || opt['value'] == 'D',
          );
          form['riskLevel'] = dOption?['value'] ?? riskLevelOptions[0]['value'];
        }
        if (isHalalOptions.isNotEmpty) {
          final noOption = isHalalOptions.firstWhereOrNull(
            (opt) => opt['label'] == '否' || opt['value'] == '0',
          );
          form['isHalal'] = noOption?['value'] ?? isHalalOptions[0]['value'];
        }
        // 企业分类默认不选中，保持为空字符串
        // if (enterpriseCategoryOptions.isNotEmpty) {
        //   form['enterpriseCategory'] = enterpriseCategoryOptions[0]['value'];
        // }
      }

      _loadSubjectTypeOptions();
    } catch (e) {
      debugPrint('加载字典失败: $e');
    }
  }

  Future<void> _loadSubjectTypeOptions() async {
    try {
      String dictType;
      if (enterpriseType.value == '1') {
        dictType = DictionaryTypes.productionSubjectType;
      } else if (enterpriseType.value == '2') {
        dictType = DictionaryTypes.circulationEntityType;
      } else {
        dictType = DictionaryTypes.cateringEntityType;
      }

      final options = await _dictController.getDictionaryOptionsMap(dictType);
      subjectTypeOptions.value = options;
    } catch (e) {
      debugPrint('加载主体类型字典失败: $e');
    }
  }

  Future<void> _loadEnterpriseDetail(int id) async {
    try {
      final enterprise = await _repository.getEnterpriseDetail(id);

      if (enterprise.enterpriseType != null) {
        enterpriseType.value = enterprise.enterpriseType.toString();
      }

      // 更新 TextEditingController 的值（不会触发 listener）
      nameController.text = enterprise.name;
      creditCodeController.text = enterprise.creditCode ?? '';
      legalPersonNameController.text = enterprise.legalPersonName ?? '';
      contactNumberController.text = enterprise.contactNumber ?? '';
      registrationAuthorityController.text =
          enterprise.registrationAuthority ?? '';
      licenseNumberController.text = enterprise.licenseNumber ?? '';
      registeredCapitalController.text =
          enterprise.registeredCapital?.toString() ?? '';
      businessAddressController.text = enterprise.businessAddress ?? '';
      businessScopeController.text = enterprise.businessScope ?? '';

      form['enterpriseCategory'] = enterprise.enterpriseCategory;
      form['registerStatus'] = enterprise.registerStatus;
      form['subjectType'] = _normalizeSubjectType(enterprise.subjectType);
      form['riskLevel'] = enterprise.riskLevel;
      form['isHalal'] = enterprise.isHalal?.toString();
      form['businessItems'] = enterprise.businessItems;
      form['businessFormat'] = enterprise.businessFormat;

      if (enterprise.establishedAt != null &&
          enterprise.establishedAt!.isNotEmpty) {
        final date = DateTime.tryParse(enterprise.establishedAt!);
        if (date != null) {
          form['establishedAt'] = CommonDatePicker.formatDate(date);
        }
      }

      if (enterprise.licenseExpireDate != null &&
          enterprise.licenseExpireDate!.isNotEmpty) {
        final date = DateTime.tryParse(enterprise.licenseExpireDate!);
        if (date != null) {
          form['licenseExpireDate'] = CommonDatePicker.formatDate(date);
        }
      }

      if (enterprise.foodCategory != null &&
          enterprise.foodCategory!.isNotEmpty) {
        // 单选模式：只取第一个值
        final categories = enterprise.foodCategory!.split(',');
        form['foodCategory'] = categories.isNotEmpty ? categories.first : null;
      }

      if (enterprise.certificates != null) {
        final certList = enterprise.certificates;
        if (certList is List) {
          final loadedCerts = certList
              .map(
                (cert) => EnterpriseCertificateInfo.fromJson(
                  cert as Map<String, dynamic>,
                ),
              )
              .toList();
          certificates.value = loadedCerts;
        }
      }
    } catch (e) {
      BrnToast.show('加载企业详情失败', Get.context!);
      Get.back();
    }
  }

  String? _normalizeSubjectType(String? value) {
    if (value == null || value.isEmpty) return null;
    final trimmed = value.replaceAll(RegExp(r'^0+'), '');
    return trimmed.isEmpty
        ? '0'
        : (trimmed.length == 1 ? '0$trimmed' : trimmed);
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
    if (ocrData['registeredCapital'] != null &&
        ocrData['registeredCapital'].toString().isNotEmpty) {
      final capital = _convertChineseCapitalToNumber(
        ocrData['registeredCapital'].toString(),
      );
      if (capital != null) {
        _updateControllerText(registeredCapitalController, capital.toString());
      }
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
    if (ocrData['issueAuthority'] != null &&
        ocrData['issueAuthority'].toString().isNotEmpty) {
      _updateControllerText(
        registrationAuthorityController,
        ocrData['issueAuthority'].toString(),
      );
    }
    if (ocrData['licenceNumber'] != null &&
        ocrData['licenceNumber'].toString().isNotEmpty) {
      _updateControllerText(
        licenseNumberController,
        ocrData['licenceNumber'].toString(),
      );
    }
    if (ocrData['standardizedValidToDate'] != null &&
        ocrData['standardizedValidToDate'].toString().isNotEmpty) {
      form['licenseExpireDate'] = ocrData['standardizedValidToDate'];
    }
    if (ocrData['businessAddress'] != null &&
        ocrData['businessAddress'].toString().isNotEmpty) {
      _updateControllerText(
        businessAddressController,
        ocrData['businessAddress'].toString(),
      );
    }
    if (ocrData['businessScope'] != null &&
        ocrData['businessScope'].toString().isNotEmpty) {
      _updateControllerText(
        businessScopeController,
        ocrData['businessScope'].toString(),
      );
    }
  }

  double? _convertChineseCapitalToNumber(String chineseStr) {
    if (chineseStr.isEmpty) return null;

    final directNum = double.tryParse(chineseStr);
    if (directNum != null) return directNum;

    final chineseNumMap = {
      '零': 0,
      '壹': 1,
      '贰': 2,
      '叁': 3,
      '肆': 4,
      '伍': 5,
      '陆': 6,
      '柒': 7,
      '捌': 8,
      '玖': 9,
      '〇': 0,
      '一': 1,
      '二': 2,
      '三': 3,
      '四': 4,
      '五': 5,
      '六': 6,
      '七': 7,
      '八': 8,
      '九': 9,
    };

    final unitMap = {
      '拾': 10,
      '十': 10,
      '佰': 100,
      '百': 100,
      '仟': 1000,
      '千': 1000,
      '万': 10000,
      '萬': 10000,
      '亿': 100000000,
      '億': 100000000,
    };

    try {
      final cleanStr = chineseStr.replaceAll(RegExp(r'[圆元整]'), '');
      int result = 0;
      int section = 0;
      int currentNum = 0;

      for (int i = 0; i < cleanStr.length; i++) {
        final char = cleanStr[i];

        if (chineseNumMap.containsKey(char)) {
          currentNum = chineseNumMap[char]!;
        } else if (unitMap.containsKey(char)) {
          final unit = unitMap[char]!;

          if (unit == 100000000) {
            section = (section + currentNum) * unit;
            result += section;
            section = 0;
            currentNum = 0;
          } else if (unit == 10000) {
            section = (section + currentNum) * unit;
            currentNum = 0;
          } else {
            section += (currentNum == 0 ? 1 : currentNum) * unit;
            currentNum = 0;
          }
        }
      }

      result += section + currentNum;
      return result / 10000;
    } catch (e) {
      return null;
    }
  }

  Future<void> handleCameraClick() async {
    // 默认使用营业执照类型
    const defaultCertType = 'business-license'; // 营业执照

    print('handleCameraClick - 使用证件类型: $defaultCertType');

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
            print('选择了选项: index=$index, certType=$defaultCertType');
            if (index == 0) {
              // 从相册选择
              print('调用 uploadCertificateFromGallery');
              certificateUploadKey.currentState?.uploadCertificateFromGallery(
                defaultCertType,
              );
            } else if (index == 1) {
              // 拍照
              print('调用 uploadCertificateWithCamera');
              certificateUploadKey.currentState?.uploadCertificateWithCamera(
                defaultCertType,
              );
            }
          },
        );
      },
    );
  }

  void onCertificatesChanged(List<EnterpriseCertificateInfo> newCertificates) {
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
        // 触发字段校验刷新
        validateField(field);
      },
    );
  }

  Future<void> selectEnterpriseCategory(BuildContext context) async {
    CommonSinglePicker.show(
      context: context,
      title: '选择企业分类',
      options: enterpriseCategoryOptions,
      selectedValue: form['enterpriseCategory'],
      onConfirm: (value) {
        form['enterpriseCategory'] = value;
        validateField('enterpriseCategory');
      },
    );
  }

  Future<void> selectRegisterStatus(BuildContext context) async {
    CommonSinglePicker.show(
      context: context,
      title: '选择登记状态',
      options: registerStatusOptions,
      selectedValue: form['registerStatus'],
      onConfirm: (value) {
        form['registerStatus'] = value;
        validateField('registerStatus');
      },
    );
  }

  Future<void> selectSubjectType(BuildContext context) async {
    if (subjectTypeOptions.isEmpty) {
      await _loadSubjectTypeOptions();
    }

    CommonSinglePicker.show(
      context: context,
      title: '选择主体类型',
      options: subjectTypeOptions,
      selectedValue: form['subjectType'],
      onConfirm: (value) {
        form['subjectType'] = _normalizeSubjectType(value?.toString());
        validateField('subjectType');
      },
    );
  }

  Future<void> selectBusinessItems(BuildContext context) async {
    CommonSinglePicker.show(
      context: context,
      title: '选择经营项目',
      options: circulationBusinessItemsOptions,
      selectedValue: form['businessItems'],
      onConfirm: (value) {
        form['businessItems'] = value;
        validateField('businessItems');
      },
    );
  }

  Future<void> selectBusinessFormat(BuildContext context) async {
    CommonSinglePicker.show(
      context: context,
      title: '选择主体业态',
      options: cateringBusinessFormatOptions,
      selectedValue: form['businessFormat'],
      onConfirm: (value) {
        form['businessFormat'] = value;
        validateField('businessFormat');
      },
    );
  }

  String? getFoodCategoryLabel() {
    final selected = form['foodCategory'];
    if (selected == null || selected.toString().isEmpty) return null;

    final opt = foodCategoryOptions.firstWhereOrNull(
      (o) => o['value'].toString() == selected.toString(),
    );
    return opt?['label'] as String?;
  }

  List<String> get foodCategoryOptionLabels {
    return foodCategoryOptions.map((opt) => opt['label'] as String).toList();
  }

  /// 选择食品类别（单选）
  Future<void> selectFoodCategory(BuildContext context) async {
    if (foodCategoryOptions.isEmpty) return;

    // 将字典选项转换为通用选择器需要的格式
    final dataList = foodCategoryOptions
        .map((opt) => {'id': opt['value'], 'name': opt['label']})
        .toList();

    // 获取当前选中的 id
    final currentSelectedIds = form['foodCategory'] != null
        ? [form['foodCategory']]
        : <dynamic>[];

    await Get.toNamed(
      Routes.COMMON_SELECTOR,
      arguments: {
        'title': '选择食品类别',
        'isMultiSelect': false,
        'showSearch': false, // 不显示搜索框
        'dataList': dataList,
        'selectedIds': currentSelectedIds,
        'onConfirm': (List<Map<String, dynamic>> selected) {
          if (selected.isNotEmpty) {
            form['foodCategory'] = selected.first['id'];
            validateField('foodCategory');
          }
        },
      },
    );
  }

  Future<void> handleSubmit() async {
    formErrors.clear();

    // 1. 校验 Mixin 中的字段
    if (!validateAllFields()) {
      BrnToast.show('请填写完整的表单信息', Get.context!);
      return;
    }

    // 2. 针对不同企业类型的额外校验（业务逻辑）
    bool hasError = false;

    // 流通企业 (type=2) 校验经营项目
    if (enterpriseType.value == '2') {
      if (form['businessItems'] == null) {
        formErrors['businessItems'] = '请选择经营项目';
        hasError = true;
      }
    }

    // 餐饮企业 (type=3) 校验主体业态
    if (enterpriseType.value == '3') {
      if (form['businessFormat'] == null) {
        formErrors['businessFormat'] = '请选择主体业态';
        hasError = true;
      }
    }

    if (hasError) {
      BrnToast.show('请填写完整的表单信息', Get.context!);
      return;
    }

    try {
      submitting.value = true;

      final certificatesJson = certificates.map((c) => c.toJson()).toList();

      final foodCategoryStr = form['foodCategory']?.toString() ?? '';

      final supplierModel = SupplierModel(
        id: isEdit.value ? enterpriseId : null,
        name: form['name'] ?? '',
        creditCode: form['creditCode'] ?? '',
        legalPersonName: form['legalPersonName'] ?? '',
        contactNumber: form['contactNumber'] ?? '',
        establishedAt: form['establishedAt'],
        enterpriseCategory: form['enterpriseCategory']?.toString(),
        registrationAuthority: form['registrationAuthority'] ?? '',
        registerStatus: form['registerStatus']?.toString(),
        licenseNumber: form['licenseNumber'] ?? '',
        licenseExpireDate: form['licenseExpireDate'],
        foodCategory: foodCategoryStr.isNotEmpty ? foodCategoryStr : null,
        registeredCapital: form['registeredCapital']?.toString(),
        subjectType: form['subjectType']?.toString(),
        riskLevel: form['riskLevel']?.toString(),
        isHalal: form['isHalal'] != null
            ? int.tryParse(form['isHalal'].toString())
            : null,
        businessItems: form['businessItems']?.toString(),
        businessFormat: form['businessFormat']?.toString(),
        businessAddress: form['businessAddress'] ?? '',
        businessScope: form['businessScope'] ?? '',
        enterpriseType: int.parse(enterpriseType.value),
        certificates: certificatesJson.isNotEmpty ? certificatesJson : null,
      );

      if (isEdit.value) {
        await _repository.updateEnterprise(supplierModel.toJson());
      } else {
        await _repository.createEnterprise(supplierModel.toJson());
      }

      submitting.value = false;

      // 使用统一的成功提示并返回方法
      await ToastUtil.successAndBack(isEdit.value ? '企业信息更新成功' : '企业信息新增成功');
    } on ApiException catch (e) {
      submitting.value = false;
      ToastUtil.error('错误: ${e.message}');
    } catch (e) {
      submitting.value = false;
      ToastUtil.error('保存失败');
    }
  }
}
