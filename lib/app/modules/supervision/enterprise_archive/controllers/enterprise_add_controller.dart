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
    'foodCategory': [], // 多选模式，使用列表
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

  // 恢复模式标记（从重复数据弹窗点击恢复进入的编辑页面）
  final isRestoreMode = false.obs;

  late DateTime minDate;
  late DateTime maxDate;
  int? enterpriseId;

  // 动态生成 GlobalKey，避免多个页面实例冲突
  late final GlobalKey<EnterpriseCertificateUploadState> certificateUploadKey;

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

    // 动态生成 GlobalKey，确保每个页面实例都有唯一的 key
    certificateUploadKey = GlobalKey<EnterpriseCertificateUploadState>();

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
        // 处理 null、空列表的情况
        if (value == null || (value is List && value.isEmpty)) {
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

      // 处理恢复模式标记
      if (args['restore'] == true || args['restore'] == '1') {
        isRestoreMode.value = true;
        print('恢复模式: true');
      }

      // 处理编辑信息
      if (args['id'] != null) {
        isEdit.value = true;
        // 安全地转换 ID，支持 int 和 String 类型
        final idValue = args['id'];
        if (idValue is int) {
          enterpriseId = idValue;
        } else if (idValue is String) {
          enterpriseId = int.tryParse(idValue);
        } else {
          enterpriseId = idValue as int?;
        }

        if (enterpriseId != null) {
          print('加载企业详情，ID: $enterpriseId');
          _loadEnterpriseDetail(enterpriseId!);
        } else {
          print('企业 ID 无效: $idValue');
        }
      }
      // 新增模式不设置默认数据
    } else if (args is int) {
      // 兼容直接传递 id 的情况（编辑模式）
      isEdit.value = true;
      enterpriseId = args;
      print('加载企业详情，ID: $enterpriseId');
      _loadEnterpriseDetail(enterpriseId!);
    }
    // 新增模式不设置默认数据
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

  /// 处理返回操作
  void handleBack() {
    // 恢复模式下返回到监管侧首页
    if (isRestoreMode.value) {
      Get.offAllNamed(Routes.SUPERVISION_HOME);
    } else {
      Get.back();
    }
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
        // 多选模式：将逗号分隔的字符串转换为列表
        final categories = enterprise.foodCategory!.split(',');
        form['foodCategory'] = categories;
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

  Future<void> selectRiskLevel(BuildContext context) async {
    CommonSinglePicker.show(
      context: context,
      title: '选择风险等级',
      options: riskLevelOptions,
      selectedValue: form['riskLevel'],
      onConfirm: (value) {
        form['riskLevel'] = value;
        validateField('riskLevel');
      },
    );
  }

  String? getFoodCategoryLabel() {
    final selected = form['foodCategory'];
    if (selected == null || (selected is List && selected.isEmpty)) return null;

    // 多选模式：显示所有选中的标签，用逗号分隔
    if (selected is List) {
      final labels = selected
          .map((value) {
            final opt = foodCategoryOptions.firstWhereOrNull(
              (o) => o['value'].toString() == value.toString(),
            );
            return opt?['label'] as String?;
          })
          .where((label) => label != null)
          .join('、');
      return labels.isNotEmpty ? labels : null;
    }

    return null;
  }

  List<String> get foodCategoryOptionLabels {
    return foodCategoryOptions.map((opt) => opt['label'] as String).toList();
  }

  /// 选择食品类别（多选）
  Future<void> selectFoodCategory(BuildContext context) async {
    if (foodCategoryOptions.isEmpty) return;

    // 将字典选项转换为通用选择器需要的格式
    final dataList = foodCategoryOptions
        .map((opt) => {'id': opt['value'], 'name': opt['label']})
        .toList();

    // 获取当前选中的 id 列表
    final currentSelectedIds = form['foodCategory'] is List
        ? List<dynamic>.from(form['foodCategory'] as List)
        : <dynamic>[];

    await Get.toNamed(
      Routes.COMMON_SELECTOR,
      arguments: {
        'title': '选择食品类别',
        'isMultiSelect': true, // 改为多选
        'showSearch': false, // 不显示搜索框
        'dataList': dataList,
        'selectedIds': currentSelectedIds,
        'onConfirm': (List<Map<String, dynamic>> selected) {
          // 多选模式：保存所有选中的 id
          form['foodCategory'] = selected.map((item) => item['id']).toList();
          validateField('foodCategory');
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
      // 多选模式：将列表转换为逗号分隔的字符串
      final foodCategoryStr = form['foodCategory'] is List
          ? (form['foodCategory'] as List).join(',')
          : '';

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

      // 编辑模式直接提交，新增模式检查重复数据
      if (isEdit.value) {
        // 恢复模式下传 addFlag: true
        final submitData = supplierModel.toJson();
        if (isRestoreMode.value) {
          submitData['addFlag'] = true;
        }
        await _repository.updateEnterprise(submitData);
        submitting.value = false;

        // 保存成功后跳转到企业档案列表页面
        await ToastUtil.successAndBack(
          '企业信息更新成功',
          backRoute: Routes.ENTERPRISE_ARCHIVE,
        );
      } else {
        // 新增模式：先检查重复数据
        try {
          final duplicateList = await _repository.checkDuplicateEnterprise(
            creditCode: supplierModel.creditCode ?? '',
            licenseNumber: supplierModel.licenseNumber ?? '',
            name: supplierModel.name,
            enterpriseType: enterpriseType.value,
          );

          submitting.value = false;

          if (duplicateList.isNotEmpty) {
            // 发现重复数据，显示选择器
            _showDuplicatePicker(duplicateList, supplierModel);
          } else {
            // 没有重复，直接提交
            await _doSubmit(supplierModel);
          }
        } catch (e) {
          // 重复检查失败时，直接提交
          submitting.value = false;
          await _doSubmit(supplierModel);
        }
      }
    } on ApiException catch (e) {
      submitting.value = false;
      ToastUtil.error('错误: ${e.message}');
    } catch (e) {
      submitting.value = false;
      ToastUtil.error('保存失败');
    }
  }

  /// 实际提交数据到服务器
  Future<void> _doSubmit(SupplierModel supplierModel) async {
    try {
      submitting.value = true;
      await _repository.createEnterprise(supplierModel.toJson());
      submitting.value = false;
      await ToastUtil.successAndBack(
        '企业信息新增成功',
        backRoute: Routes.ENTERPRISE_ARCHIVE,
      );
    } on ApiException catch (e) {
      submitting.value = false;
      ToastUtil.error('错误: ${e.message}');
    } catch (e) {
      submitting.value = false;
      ToastUtil.error('保存失败');
    }
  }

  /// 显示重复数据选择器
  void _showDuplicatePicker(
    List<SupplierModel> duplicateList,
    SupplierModel pendingData,
  ) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.9, // 设置高度为屏幕的 90%
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          children: [
            // 标题栏
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      '发现相似企业信息',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Icon(Icons.close, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            // 提示信息
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E6),
                border: Border.all(color: const Color(0xFFFFD591)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Color(0xFFFA8C16), size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '系统检测到已存在与您填写信息相似的企业记录。\n如需使用已有记录，请点击下方列表中的「恢复」按钮进入编辑页面；\n如确认为新企业，请点击「确认保存」继续添加。',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8C5A00),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 重复企业列表
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: duplicateList.length,
                itemBuilder: (context, index) {
                  final enterprise = duplicateList[index];
                  return _buildDuplicateCard(enterprise);
                },
              ),
            ),
            // 底部按钮
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        _doSubmit(pendingData);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1890FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        '确认保存',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
    );
  }

  /// 构建重复企业卡片
  Widget _buildDuplicateCard(SupplierModel enterprise) {
    return CommonCard(
      title: enterprise.name,
      headerRight: ElevatedButton(
        onPressed: () async {
          print('恢复按钮点击 - 企业ID: ${enterprise.id}');

          // 先关闭底部弹窗
          Get.back();
          print('已关闭底部弹窗');

          // 等待弹窗关闭动画完成
          await Future.delayed(const Duration(milliseconds: 300));

          // 直接在当前页面加载企业数据，不跳转
          print('在当前页面加载企业数据，ID: ${enterprise.id}');
          isEdit.value = true;
          isRestoreMode.value = true;
          enterpriseId = enterprise.id;

          if (enterprise.enterpriseType != null) {
            enterpriseType.value = enterprise.enterpriseType.toString();
          }

          await _loadEnterpriseDetail(enterprise.id!);
          print('企业数据加载完成');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF52C41A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        child: const Text('恢复', style: TextStyle(fontSize: 13)),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('统一社会信用代码', enterprise.creditCode ?? '-'),
          _buildInfoRow('许可证号', enterprise.licenseNumber ?? '-'),
          _buildInfoRow('法定代表人', enterprise.legalPersonName ?? '-'),
          _buildInfoRow('联系电话', enterprise.contactNumber ?? '-'),
          if (enterprise.businessAddress != null &&
              enterprise.businessAddress!.isNotEmpty)
            _buildInfoRow('经营地址', enterprise.businessAddress!),
        ],
      ),
    );
  }

  /// 构建信息行
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label：',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
            ),
          ),
        ],
      ),
    );
  }
}
