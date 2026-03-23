import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'package:food_app/app/routes/app_pages.dart';
import '../../../../widgets/index.dart';
import '../../../dictionary/index.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../../data/repositories/enterprise_repository.dart';
import '../../../../data/repositories/food_repository.dart';
import '../../../../data/models/food_model.dart';
import '../../../../data/models/enforcement_file.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../core/mixins/form_validation_mixin.dart';
import '../../../../services/food_file_upload_service.dart';
import 'food_detail_controller.dart';

class FoodAddController extends GetxController with FormValidationMixin {
  final ImagePicker _imagePicker = ImagePicker();
  final DictionaryController _dictController = Get.find<DictionaryController>();
  final SupplierRepository _supplierRepository = Get.find<SupplierRepository>();
  final EnterpriseRepository _enterpriseRepository = EnterpriseRepository();
  final FoodRepository _foodRepository = Get.find<FoodRepository>();
  final AuthController _authController = Get.find<AuthController>();
  late final FoodFileUploadService _foodFileUploadService;

  // 字典类型常量
  static const String _dictFoodCategory = DictionaryTypes.foodCategory;
  static const String _dictFoodSource = DictionaryTypes.foodSource;
  static const String _dictIsHalal = DictionaryTypes.isHalal;

  final form = <String, dynamic>{
    'foodCode': '',
    'foodName': '',
    'manufacturer': '',
    'batchNumber': '',
    'createdAt': null,
    'category': null,
    'source': null,
    'supplierId': null,
    'supplierName': '',
    'expiresAt': null,
    'specifications': '',
    'inspectionReportNo': '',
    'ingredients': '',
    'isHalalUi': '0',
    'inspectionReportUrl': '',
  }.obs;

  final attachments = <Map<String, dynamic>>[].obs;
  final cooperativeEnterprises = <Map<String, dynamic>>[].obs;
  final detailEnterpriseIds = <int>[].obs;
  final categoryOptions = <Map<String, dynamic>>[].obs;
  final sourceOptions = <Map<String, dynamic>>[].obs;
  final halalOptions = <Map<String, dynamic>>[].obs;
  final supplierList = <Map<String, dynamic>>[].obs;
  final supplierLoading = false.obs;
  final supplierFinished = false.obs;
  final supplierTotal = 0.obs;
  final enterpriseList = <Map<String, dynamic>>[].obs;
  final enterpriseLoading = false.obs;
  final enterpriseFinished = false.obs;
  final enterpriseTotal = 0.obs;
  final enterpriseTempSelected = <int>[].obs;
  final isEdit = false.obs;
  final submitting = false.obs;
  final isMeatCategory = false.obs;
  final isSupplierDisabled = false.obs;
  final canOperate = true.obs;
  final foodDetail = Rxn<FoodModel>();

  // 表单错误提示
  final formErrors = <String, String>{}.obs;

  /// 生产厂家是否应该置灰（自产时置灰）
  bool get isManufacturerDisabled {
    return form['source']?.toString() == '1';
  }

  String supplierSearchName = '';
  int supplierPageNum = 1;
  final supplierPageSize = 10;
  String enterpriseSearchName = '';
  int enterprisePageNum = 1;
  final enterprisePageSize = 10;
  late DateTime minDate;
  late DateTime maxDate;
  int? foodId; // 编辑时的食品 ID

  // 创建持久的 TextEditingController
  late final TextEditingController foodCodeController;
  late final TextEditingController foodNameController;
  late final TextEditingController manufacturerController;
  late final TextEditingController batchNumberController;
  late final TextEditingController specificationsController;
  late final TextEditingController inspectionReportNoController;
  late final TextEditingController ingredientsController;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    minDate = DateTime(now.year - 50, 1, 1);
    maxDate = DateTime(now.year + 50, 12, 31);

    // 初始化 FoodFileUploadService
    try {
      _foodFileUploadService = Get.find<FoodFileUploadService>();
    } catch (e) {
      _foodFileUploadService = FoodFileUploadService();
    }

    // 初始化 TextEditingController
    foodCodeController = TextEditingController();
    foodNameController = TextEditingController();
    manufacturerController = TextEditingController();
    batchNumberController = TextEditingController();
    specificationsController = TextEditingController();
    inspectionReportNoController = TextEditingController();
    ingredientsController = TextEditingController();

    // 初始化时供应商字段为禁用状态(因为食品来源未选择)
    isSupplierDisabled.value = true;

    _loadDictOptions();

    // 添加字段校验
    addFieldValidation(
      'foodName',
      foodNameController,
      FormValidators.required(() => foodNameController.text, fieldName: '食品名称'),
    );

    addFieldValidation(
      'manufacturer',
      manufacturerController,
      FormValidators.required(
        () => manufacturerController.text,
        fieldName: '生产厂家',
      ),
    );

    addFieldValidation(
      'batchNumber',
      batchNumberController,
      FormValidators.required(
        () => batchNumberController.text,
        fieldName: '生产批次',
      ),
    );

    // 规格、检验报告编号、配料表都是非必填字段，不添加校验规则

    // 添加选择框字段校验
    addSelectFieldValidation(
      'createdAt',
      () => form['createdAt'],
      FormValidators.required(() => form['createdAt'], fieldName: '生产日期'),
    );

    addSelectFieldValidation(
      'category',
      () => form['category'],
      FormValidators.required(() => form['category'], fieldName: '类别'),
    );

    addSelectFieldValidation(
      'source',
      () => form['source'],
      FormValidators.required(() => form['source'], fieldName: '食品来源'),
    );

    // 处理编辑模式
    final args = Get.arguments;
    if (args != null) {
      print('食品新增: 接收到的参数=$args, 类型=${args.runtimeType}');
      print('食品新增: 完整入参=${jsonEncode(args)}');
    }

    if (args is int) {
      // 从详情页传过来的是食品 ID（整数）
      isEdit.value = true;
      _loadFoodDetail(args);
    } else if (args is String) {
      // 兼容字符串格式
      isEdit.value = true;
      final foodIdValue = int.tryParse(args);
      if (foodIdValue != null) {
        _loadFoodDetail(foodIdValue);
      }
    }
  }

  @override
  void onClose() {
    // 释放 TextEditingController
    foodCodeController.dispose();
    foodNameController.dispose();
    manufacturerController.dispose();
    batchNumberController.dispose();
    specificationsController.dispose();
    inspectionReportNoController.dispose();
    ingredientsController.dispose();
    super.onClose();
  }

  /// 加载食品详情用于编辑
  Future<void> _loadFoodDetail(int id) async {
    try {
      foodId = id; // 保存食品 ID
      final food = await _foodRepository.getFoodDetail(id);

      // 保存食品详情
      foodDetail.value = food;

      // 设置 canOperate 标志
      canOperate.value = food.canOperate ?? true;

      // 更新 TextEditingController 的值（不会触发 listener）
      foodCodeController.text = food.foodCode ?? '';
      foodNameController.text = food.foodName;
      manufacturerController.text = food.manufacturer ?? '';
      batchNumberController.text = food.batchNumber ?? '';
      specificationsController.text = food.specifications ?? '';
      inspectionReportNoController.text = food.inspectionReportNo ?? '';
      ingredientsController.text = food.ingredients ?? '';

      // 填充表单数据
      form['foodCode'] = food.foodCode ?? '';
      form['foodName'] = food.foodName;
      form['manufacturer'] = food.manufacturer ?? '';
      form['batchNumber'] = food.batchNumber ?? '';
      form['createdAt'] = food.createdAt;
      form['category'] = food.category;
      form['source'] = food.source;
      form['supplierId'] = food.supplierId;
      form['supplierName'] = food.supplierName ?? '';
      form['expiresAt'] = food.expiresAt;
      form['specifications'] = food.specifications ?? '';
      form['inspectionReportNo'] = food.inspectionReportNo ?? '';
      form['ingredients'] = food.ingredients ?? '';
      form['isHalalUi'] = (food.isHalal ?? false) ? '1' : '0';
      form['inspectionReportUrl'] = food.inspectionReportUrl ?? '';

      // 处理供应商禁用状态
      if (food.source != null && food.source.toString() == '1') {
        isSupplierDisabled.value = true;
        // 如果是自产，从企业信息获取生产厂家
        _setManufacturerFromUserInfo();
      } else {
        isSupplierDisabled.value = false;
      }

      // 加载合作企业
      if (food.enterpriseList != null && food.enterpriseList!.isNotEmpty) {
        cooperativeEnterprises.value = food.enterpriseList!
            .map((e) => {'id': e.id, 'name': e.name})
            .toList();
        detailEnterpriseIds.value = food.enterpriseList!
            .map((e) => e.id ?? 0)
            .where((id) => id > 0)
            .toList();
      }

      // 加载附件
      if (food.attachments != null && food.attachments!.isNotEmpty) {
        attachments.value = food.attachments!
            .map((e) => {'fileUrl': e.fileUrl, 'fileId': e.fileId})
            .toList();
      }

      print(
        '食品新增: 加载食品详情成功，foodName=${food.foodName}, canOperate=${canOperate.value}',
      );
    } catch (e) {
      print('食品新增: 加载食品详情失败，错误=$e');
      Get.snackbar('错误', '加载食品详情失败');
    }
  }

  /// 从接口加载字典数据
  Future<void> _loadDictOptions() async {
    try {
      // 并行加载多个字典
      final results = await Future.wait([
        _dictController.getDictionaryOptionsMap(_dictFoodCategory),
        _dictController.getDictionaryOptionsMap(_dictFoodSource),
        _dictController.getDictionaryOptionsMap(_dictIsHalal),
      ]);

      categoryOptions.value = results[0];
      sourceOptions.value = results[1];
      halalOptions.value = results[2];

      print(
        '字典加载成功 - 类别: ${categoryOptions.length}, 来源: ${sourceOptions.length}, 清真: ${halalOptions.length}',
      );
    } catch (e) {
      print('加载字典数据失败: $e');
      Get.snackbar('错误', '加载字典数据失败');
    }
  }

  // 使用通用日期选择器（Bruno 滚轮）
  Future<void> selectDate(BuildContext context, String field) async {
    CommonDatePicker.showDatePicker(
      context: context,
      initialDate: CommonDatePicker.parseDate(form[field]) ?? DateTime.now(),
      minDate: minDate,
      maxDate: maxDate,
      onConfirm: (selectedDate) {
        form[field] = CommonDatePicker.formatDate(selectedDate);
        if (field == 'createdAt' && form['expiresAt'] == null) {
          form['expiresAt'] = CommonDatePicker.formatDate(
            selectedDate.add(const Duration(days: 1)),
          );
        }
        checkMeatCategory();
        // 触发字段校验
        validateField(field);
      },
    );
  }

  // 选择类别
  void selectCategory(BuildContext context) {
    CommonSinglePicker.show(
      context: context,
      title: '选择类别',
      options: categoryOptions,
      selectedValue: form['category'],
      onConfirm: (value) {
        form['category'] = value;
        checkMeatCategory();
        // 触发字段校验
        validateField('category');
      },
    );
  }

  // 选择食品来源
  void selectSource(BuildContext context) async {
    // 如果 canOperate 为 false，不允许修改食品来源
    if (!canOperate.value) {
      Get.snackbar('提示', '无权修改食品来源');
      return;
    }

    // 如果是编辑模式，需要检查是否存在进货台账
    if (isEdit.value && foodId != null) {
      try {
        final exists = await _foodRepository.checkPurchaseLedgerExists(foodId!);
        if (exists) {
          Get.snackbar('提示', '该食品已有进货台账，不能修改食品来源');
          return;
        }
      } catch (e) {
        print('检查进货台账失败: $e');
        // 如果接口调用失败，继续允许操作
      }
    }

    CommonSinglePicker.show(
      context: context,
      title: '选择食品来源',
      options: sourceOptions,
      selectedValue: form['source'],
      onConfirm: (value) {
        form['source'] = value;
        if (value.toString() == '1') {
          // 选择自产 - 清空供应商信息，并从用户信息获取生产厂家
          form['supplierId'] = null;
          form['supplierName'] = '';
          isSupplierDisabled.value = true;
          _setManufacturerFromUserInfo();
        } else {
          // 选择供应商 - 清空生产厂家
          isSupplierDisabled.value = false;
          manufacturerController.text = '';
          form['manufacturer'] = '';
        }
        form.refresh(); // 手动触发更新
        // 触发字段校验
        validateField('source');
      },
    );
  }

  /// 处理食品来源变化
  void _handleSourceChange() {
    final source = form['source'];
    if (source == null) return;

    if (source.toString() == '1') {
      // 自产：生产厂家置灰并从用户信息获取
      _setManufacturerFromUserInfo();
    }
  }

  /// 从用户信息中设置生产厂家
  void _setManufacturerFromUserInfo() {
    try {
      final enterprise = _authController.enterprise.value;
      if (enterprise != null &&
          enterprise.name != null &&
          enterprise.name!.isNotEmpty) {
        manufacturerController.text = enterprise.name!;
        form['manufacturer'] = enterprise.name!;
      }
    } catch (e) {
      print('获取企业信息失败: $e');
    }
  }

  void checkMeatCategory() {
    final category = form['category'];
    if (category == null) {
      isMeatCategory.value = false;
      return;
    }
    final categoryItem = categoryOptions.firstWhereOrNull(
      (opt) => opt['value'].toString() == category.toString(),
    );
    isMeatCategory.value = categoryItem?['label']?.contains('肉') ?? false;
  }

  bool isSupplierSourceSelected() {
    final source = form['source'];
    return source != null && source.toString() != '1';
  }

  // 获取供应商字段的提示文本
  String getSupplierHint() {
    if (form['source'] == null) {
      return '请先选择食品来源';
    }
    if (form['source'].toString() == '1') {
      return '自产食品没有供应商';
    }
    return '请选择供应商';
  }

  Future<void> fetchSupplierList({bool isLoadMore = false}) async {
    if (supplierLoading.value) return;
    supplierLoading.value = true;
    try {
      final res = await _supplierRepository.getSupplierList(
        pageNum: supplierPageNum,
        pageSize: supplierPageSize,
        supplierName: supplierSearchName.isEmpty ? null : supplierSearchName,
      );

      final mapped = res.list
          .map((item) => {'id': item.id, 'name': item.name})
          .toList();

      if (isLoadMore) {
        supplierList.addAll(mapped);
      } else {
        supplierList.value = mapped;
      }

      supplierTotal.value = res.total;
      supplierFinished.value =
          !res.hasMore || supplierList.length >= supplierTotal.value;
    } catch (e) {
      print('获取供应商列表失败: $e');
      Get.snackbar('错误', '获取供应商列表失败');
    } finally {
      supplierLoading.value = false;
    }
  }

  void handleSupplierPickerOpen() {
    supplierSearchName = '';
    supplierPageNum = 1;
    supplierFinished.value = false;
    fetchSupplierList();
  }

  void handleSupplierPickerSearch(String keyword) {
    supplierSearchName = keyword.trim();
    supplierPageNum = 1;
    supplierFinished.value = false;
    fetchSupplierList();
  }

  // 打开供应商选择页面
  Future<void> openSupplierSelector() async {
    // 如果 canOperate 为 false，不允许修改供应商
    if (!canOperate.value) {
      Get.snackbar('提示', '无权修改供应商');
      return;
    }

    // 如果是编辑模式，需要检查是否存在进货台账
    if (isEdit.value && foodId != null) {
      try {
        final exists = await _foodRepository.checkPurchaseLedgerExists(foodId!);
        if (exists) {
          Get.snackbar('提示', '该食品已有进货台账，不能修改供应商');
          return;
        }
      } catch (e) {
        print('检查进货台账失败: $e');
        // 如果接口调用失败，继续允许操作
      }
    }

    // 检查是否已选择食品来源
    if (form['source'] == null) {
      Get.snackbar('提示', '请先选择食品来源');
      return;
    }

    // 检查是否选择了自产
    if (form['source'].toString() == '1') {
      Get.snackbar('提示', '自产食品无需选择供应商');
      return;
    }

    await fetchSupplierList();
    await Get.toNamed(
      Routes.COMMON_SELECTOR,
      arguments: {
        'title': '选择供应商',
        'isMultiSelect': false,
        'dataList': supplierList,
        'selectedIds': form['supplierId'] != null ? [form['supplierId']] : [],
        'onConfirm': (List<Map<String, dynamic>> selected) {
          if (selected.isNotEmpty) {
            final supplier = selected.first;
            form['supplierId'] = supplier['id'];
            form['supplierName'] = supplier['name'] ?? '';
          }
        },
      },
    );
  }

  Future<void> fetchEnterpriseList({bool isLoadMore = false}) async {
    if (enterpriseLoading.value) return;
    enterpriseLoading.value = true;
    try {
      final res = await _enterpriseRepository.getEnterpriseList(
        pageNum: enterprisePageNum,
        pageSize: enterprisePageSize,
        name: enterpriseSearchName.isEmpty ? null : enterpriseSearchName,
        enterpriseType: '2,3', // 2: 供应商, 3: 合作企业
      );

      final mapped = res.list
          .map((item) => {'id': item.id, 'name': item.name})
          .toList();

      if (isLoadMore) {
        enterpriseList.addAll(mapped);
      } else {
        enterpriseList.value = mapped;
      }

      enterpriseTotal.value = res.total;
      enterpriseFinished.value =
          !res.hasMore || enterpriseList.length >= enterpriseTotal.value;
    } catch (e) {
      print('获取企业列表失败: $e');
      Get.snackbar('错误', '获取企业列表失败');
    } finally {
      enterpriseLoading.value = false;
    }
  }

  void openEnterprisePopup() {
    if (detailEnterpriseIds.isNotEmpty) {
      enterpriseTempSelected.value = [...detailEnterpriseIds];
    } else {
      enterpriseTempSelected.value = cooperativeEnterprises
          .map((e) => (e['id'] as num).toInt())
          .toList();
    }
    enterpriseSearchName = '';
    enterpriseFinished.value = false;
    enterprisePageNum = 1;
    enterpriseList.value = [];
    fetchEnterpriseList();
  }

  // 打开合作企业选择页面
  Future<void> openEnterpriseSelector() async {
    await fetchEnterpriseList();
    final selectedIds = detailEnterpriseIds.isNotEmpty
        ? detailEnterpriseIds
        : cooperativeEnterprises.map((e) => (e['id'] as num).toInt()).toList();

    await Get.toNamed(
      Routes.COMMON_SELECTOR,
      arguments: {
        'title': '选择合作企业',
        'isMultiSelect': true,
        'dataList': enterpriseList,
        'selectedIds': selectedIds,
        'onConfirm': (List<Map<String, dynamic>> selected) {
          cooperativeEnterprises.value = selected;
          detailEnterpriseIds.value = selected
              .map((e) => (e['id'] as num).toInt())
              .toList();
        },
      },
    );
  }

  void handleEnterpriseSearch(String keyword) {
    enterpriseSearchName = keyword.trim();
    enterprisePageNum = 1;
    enterpriseFinished.value = false;
    fetchEnterpriseList();
  }

  void toggleEnterpriseSelection(Map<String, dynamic> item) {
    final idNum = (item['id'] as num).toInt();
    if (enterpriseTempSelected.contains(idNum)) {
      enterpriseTempSelected.remove(idNum);
    } else {
      enterpriseTempSelected.add(idNum);
    }
  }

  bool isEnterpriseSelected(dynamic id) {
    final idNum = (id as num).toInt();
    return enterpriseTempSelected.contains(idNum);
  }

  void handleEnterpriseConfirm() {
    final selectedIds = [...enterpriseTempSelected];
    final map = <int, String>{};
    for (var e in cooperativeEnterprises) {
      map[(e['id'] as num).toInt()] = e['name'] ?? '';
    }
    for (var item in enterpriseList) {
      final idNum = (item['id'] as num).toInt();
      if (selectedIds.contains(idNum)) {
        map[idNum] = item['name'] ?? '';
      }
    }
    cooperativeEnterprises.value = selectedIds
        .map((id) => {'id': id, 'name': map[id] ?? ''})
        .toList();
    detailEnterpriseIds.value = selectedIds;
  }

  void removeCooperativeEnterprise(int id) async {
    // 如果是编辑模式，需要调用接口检查是否可以删除
    if (isEdit.value && foodId != null) {
      try {
        final result = await _foodRepository.checkPartnerCanDelete(foodId!, id);
        final canDelete = result['canDelete'] as bool? ?? false;
        final message = result['message'] as String? ?? '该合作企业存在关联数据，无法删除';

        print('删除合作企业检查结果: canDelete=$canDelete, message=$message');

        if (!canDelete) {
          print('不能删除，显示错误信息');
          Get.snackbar('提示', message);
          return;
        }
        print('可以删除，继续执行删除操作');
      } catch (e) {
        print('检查合作企业删除权限失败: $e');
        // 如果接口调用失败，继续允许操作
      }
    }

    print('执行删除操作，删除企业ID: $id');
    cooperativeEnterprises.removeWhere((e) => (e['id'] as num).toInt() == id);
    detailEnterpriseIds.removeWhere((x) => x == id);
  }

  Future<void> uploadInspectionReport() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        // 获取文件大小
        final file = File(image.path);
        final fileSize = await file.length();

        // 创建 EnforcementFile 对象用于上传
        final enforcementFile = EnforcementFile(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          fileName: image.name,
          filePath: image.path,
          fileSize: fileSize,
          type: FileType.photo,
          duration: 0,
          createTime: DateTime.now(),
          uploaded: false,
        );

        // 调用食品文件上传服务
        final result = await _foodFileUploadService.uploadFile(enforcementFile);

        if (result['success'] == true) {
          form['inspectionReportUrl'] = result['url'] ?? '';
          ToastUtil.success('检验报告上传成功');
        } else {
          ToastUtil.error('检验报告上传失败: ${result['error']}');
        }
      }
    } catch (e) {
      ToastUtil.error('检验报告上传失败: $e');
    }
  }

  Future<void> uploadAttachments() async {
    try {
      final List<XFile>? images = await _imagePicker.pickMultiImage();
      if (images != null && images.isNotEmpty) {
        // 创建 EnforcementFile 列表
        final filesToUpload = <EnforcementFile>[];
        for (var i = 0; i < images.length && i < 10; i++) {
          final image = images[i];
          final file = File(image.path);
          final fileSize = await file.length();

          filesToUpload.add(
            EnforcementFile(
              id:
                  DateTime.now().millisecondsSinceEpoch.toString() +
                  i.toString(),
              fileName: image.name,
              filePath: image.path,
              fileSize: fileSize,
              type: FileType.photo,
              duration: 0,
              createTime: DateTime.now(),
              uploaded: false,
            ),
          );
        }

        // 调用批量上传服务
        final result = await _foodFileUploadService.batchUploadFiles(
          filesToUpload,
        );

        if (result['success'] as int > 0) {
          // 添加上传成功的文件
          final uploadedFiles =
              result['uploadedFiles'] as List<Map<String, dynamic>>?;
          if (uploadedFiles != null) {
            attachments.addAll(uploadedFiles);
          }
          ToastUtil.success('附件上传完成');
        } else {
          ToastUtil.error('附件上传失败');
        }
      }
    } catch (e) {
      ToastUtil.error('附件上传失败: $e');
    }
  }

  void removeAttachment(int index) {
    attachments.removeAt(index);
  }

  Future<void> handleSubmit() async {
    // 清除之前的错误
    formErrors.clear();

    // 验证所有字段
    final validationResult = validateAllFields();
    if (!validationResult) {
      Get.snackbar('提示', '请填写完整的表单信息');
      return;
    }

    // 额外的业务逻辑校验
    bool hasError = false;

    // 只在新增模式或 canOperate 为 true 时检查食品来源和供应商
    if (canOperate.value) {
      if (isSupplierSourceSelected() && form['supplierId'] == null) {
        formErrors['supplier'] = '请选择供应商';
        hasError = true;
      }
    }

    if (isMeatCategory.value &&
        (form['inspectionReportUrl'] ?? '').toString().isEmpty) {
      formErrors['inspectionReport'] = '肉制品必须上传检验报告';
      hasError = true;
    }

    // 如果有错误,显示提示并返回
    if (hasError) {
      Get.snackbar('提示', '请填写完整的表单信息');
      return;
    }

    try {
      submitting.value = true;

      // 构建 FoodModel - 从 TextEditingController 中读取最新值
      // 当 canOperate 为 false 时，使用原始值；否则使用表单中的值
      final finalSource = canOperate.value
          ? form['source']?.toString()
          : foodDetail.value?.source?.toString();
      final finalSupplierId = canOperate.value
          ? (form['supplierId'] as int?)
          : foodDetail.value?.supplierId;
      final finalSupplierName = canOperate.value
          ? (form['supplierName'] ?? '')
          : (foodDetail.value?.supplierName ?? '');
      final finalIsAutoProduced = finalSource?.toString() == '1';

      final foodModel = FoodModel(
        id: isEdit.value ? foodId : null,
        foodName: foodNameController.text,
        foodCode: foodCodeController.text,
        manufacturer: manufacturerController.text,
        batchNumber: batchNumberController.text,
        createdAt: form['createdAt'],
        category: form['category']?.toString(),
        source: finalSource,
        supplierId: finalIsAutoProduced ? null : finalSupplierId,
        supplierName: finalIsAutoProduced ? '' : finalSupplierName,
        expiresAt: form['expiresAt'],
        specifications: specificationsController.text,
        inspectionReportNo: inspectionReportNoController.text,
        ingredients: ingredientsController.text,
        isHalal: form['isHalalUi'] == '1',
        inspectionReportUrl: form['inspectionReportUrl'] ?? '',
        attachments: attachments.isNotEmpty
            ? attachments
                  .map(
                    (a) => FoodAttachmentItem(
                      fileId: a['fileId'] as int?,
                      fileUrl: a['fileUrl'] as String? ?? '',
                    ),
                  )
                  .toList()
            : null,
        enterprises: detailEnterpriseIds.isNotEmpty
            ? detailEnterpriseIds.map((id) => EnterpriseItem(id: id)).toList()
            : null,
      );

      // 调用API
      if (isEdit.value) {
        await _foodRepository.updateFood(foodModel);
        submitting.value = false;

        // 设置刷新标志
        if (Get.isRegistered<FoodDetailController>()) {
          try {
            final detailController = Get.find<FoodDetailController>();
            detailController.needRefreshList = true;
          } catch (e) {
            print('无法找到详情控制器: $e');
          }
        }

        // 修改成功，返回详情页并显示成功提示
        Get.back(result: true);
        await Future.delayed(const Duration(milliseconds: 100));
        ToastUtil.success('修改成功');
      } else {
        await _foodRepository.createFood(foodModel);
        submitting.value = false;

        // 设置刷新标志，然后返回
        if (Get.isRegistered<FoodDetailController>()) {
          try {
            final detailController = Get.find<FoodDetailController>();
            detailController.needRefreshList = true;
          } catch (e) {
            print('无法找到详情控制器: $e');
          }
        }

        // 新增成功，返回列表页并显示成功提示
        await ToastUtil.successAndBack('新增成功');
      }
    } on ApiException catch (e) {
      submitting.value = false;
      // 显示服务器返回的具体错误信息
      Get.snackbar('错误', e.message);
    } catch (e) {
      submitting.value = false;
      // 其他未知错误
      Get.snackbar('错误', '保存失败: $e');
    }
  }
}
