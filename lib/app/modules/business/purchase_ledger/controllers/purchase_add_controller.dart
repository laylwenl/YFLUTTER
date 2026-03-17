import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../widgets/index.dart';
import '../../../dictionary/index.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../data/repositories/food_repository.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../../data/repositories/purchase_repository.dart';
import '../../../../data/models/purchase_model.dart';
import '../../../../data/models/food_model.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/mixins/form_validation_mixin.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../routes/app_pages.dart';
import 'purchase_detail_controller.dart';
import 'purchase_ledger_controller.dart';

/// 进货台账新增/修改控制器
class PurchaseAddController extends GetxController with FormValidationMixin {
  final ImagePicker _imagePicker = ImagePicker();
  final DictionaryController _dictController = Get.find<DictionaryController>();
  final FoodRepository _foodRepository = Get.find<FoodRepository>();
  final SupplierRepository _supplierRepository = Get.find<SupplierRepository>();
  final PurchaseRepository _purchaseRepository = PurchaseRepository();

  // 字典类型常量
  static const String _dictVoucherType = 'VOUCHER_TYPE';
  static const String _dictAcceptResult = 'ACCEPT_RESULT';

  final form = <String, dynamic>{
    'purchaseDate': null,
    'foodId': null,
    'foodName': '',
    'voucherType': null,
    'voucherNumber': '',
    'quantity': null,
    'unit': '',
    'inspector': '',
    'inspectionResult': null,
    'storageConditions': '',
  }.obs;

  // 食品信息 - 使用独立的响应式变量以便 UI 更新
  final foodCode = ''.obs;
  final specification = ''.obs;
  final manufacturer = ''.obs;
  final batchNumber = ''.obs;
  final productionDate = ''.obs;
  final expiryDate = ''.obs;

  // 供应商信息 - 使用独立的响应式变量
  final supplierId = Rxn<int>();
  final supplierName = ''.obs;
  final supplierPhone = ''.obs;

  // 创建持久的 TextEditingController
  late final TextEditingController quantityController;
  late final TextEditingController unitController;
  late final TextEditingController voucherNumberController;
  late final TextEditingController inspectorController;
  late final TextEditingController storageConditionsController;

  // 只读字段的 TextEditingController
  late final TextEditingController foodCodeController;
  late final TextEditingController specificationController;
  late final TextEditingController manufacturerController;
  late final TextEditingController batchNumberController;
  late final TextEditingController productionDateController;
  late final TextEditingController expiryDateController;
  late final TextEditingController supplierPhoneController;

  final attachments = <Map<String, dynamic>>[].obs;
  final voucherTypeOptions = <Map<String, dynamic>>[].obs;
  final acceptResultOptions = <Map<String, dynamic>>[].obs;
  final foodList = <Map<String, dynamic>>[].obs;
  final foodLoading = false.obs;
  final foodFinished = false.obs;
  final foodTotal = 0.obs;
  final supplierList = <Map<String, dynamic>>[].obs;
  final supplierLoading = false.obs;
  final supplierFinished = false.obs;
  final supplierTotal = 0.obs;
  final isEdit = false.obs;
  final submitting = false.obs;
  final isFromFoodPage = false.obs;
  final foodDetail = Rxn<FoodModel>();

  // 标记是否需要刷新列表页
  bool needRefreshList = false;

  // 表单错误提示
  final formErrors = <String, String>{}.obs;

  String foodSearchName = '';
  int foodPageNum = 1;
  final foodPageSize = 10;
  int supplierPageNum = 1;
  final supplierPageSize = 10;
  late DateTime minDate;
  late DateTime maxDate;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    minDate = DateTime(now.year - 50, 1, 1);
    maxDate = DateTime(now.year + 50, 12, 31);

    // 初始化 TextEditingController
    quantityController = TextEditingController();
    unitController = TextEditingController();
    voucherNumberController = TextEditingController();
    inspectorController = TextEditingController();
    storageConditionsController = TextEditingController();

    // 初始化只读字段的 TextEditingController
    foodCodeController = TextEditingController();
    specificationController = TextEditingController();
    manufacturerController = TextEditingController();
    batchNumberController = TextEditingController();
    productionDateController = TextEditingController();
    expiryDateController = TextEditingController();
    supplierPhoneController = TextEditingController();

    // 监听 controller 变化并更新 form
    quantityController.addListener(() {
      form['quantity'] = quantityController.text;
      formErrors.remove('quantity');
    });
    unitController.addListener(() {
      form['unit'] = unitController.text;
    });
    voucherNumberController.addListener(() {
      form['voucherNumber'] = voucherNumberController.text;
    });
    inspectorController.addListener(() {
      form['inspector'] = inspectorController.text;
    });
    storageConditionsController.addListener(() {
      form['storageConditions'] = storageConditionsController.text;
    });

    _loadDictOptions();
    _initializeForm();

    // 添加字段校验
    addFieldValidation(
      'quantity',
      quantityController,
      FormValidators.required(() => quantityController.text, fieldName: '采购数量'),
    );

    // 添加选择框字段校验
    addSelectFieldValidation(
      'foodId',
      () => form['foodId'],
      FormValidators.required(() => form['foodId'], fieldName: '食品'),
    );

    addSelectFieldValidation(
      'purchaseDate',
      () => form['purchaseDate'],
      FormValidators.required(() => form['purchaseDate'], fieldName: '采购日期'),
    );
  }

  @override
  void onClose() {
    // 释放 TextEditingController
    quantityController.dispose();
    unitController.dispose();
    voucherNumberController.dispose();
    inspectorController.dispose();
    storageConditionsController.dispose();

    // 释放只读字段的 TextEditingController
    foodCodeController.dispose();
    specificationController.dispose();
    manufacturerController.dispose();
    batchNumberController.dispose();
    productionDateController.dispose();
    expiryDateController.dispose();
    supplierPhoneController.dispose();
    super.onClose();
  }

  /// 初始化表单
  Future<void> _initializeForm() async {
    final args = Get.arguments;

    // 检查是否从食品信息页面跳转
    if (args is Map<String, dynamic> && args['fromFoodInfo'] == true) {
      isFromFoodPage.value = true;
      // 存储食品详情，用于判断是否自产
      foodDetail.value = FoodModel(
        id: args['id'],
        foodName: args['foodName'] ?? '',
        foodCode: args['foodCode'],
        specifications: args['specifications'],
        manufacturer: args['manufacturer'],
        batchNumber: args['batchNumber'],
        createdAt: args['createdAt'],
        expiresAt: args['expiresAt'],
        source: args['source']?.toString(),
        supplierId: args['supplierId'],
      );
      await _loadFoodDataFromFoodPage(args);
    } else if (args != null && args is int) {
      // 编辑模式
      isEdit.value = true;
      await _loadDetail(args);
    } else {
      // 新增模式 - 重置所有表单数据
      _resetForm();
    }
  }

  /// 重置表单数据
  void _resetForm() {
    form['purchaseDate'] = null;
    form['foodId'] = null;
    form['foodName'] = '';
    form['voucherType'] = null;
    form['voucherNumber'] = '';
    form['quantity'] = null;
    form['unit'] = '';
    form['inspector'] = '';
    form['inspectionResult'] = null;
    form['storageConditions'] = '';

    // 重置食品信息
    foodCode.value = '';
    specification.value = '';
    manufacturer.value = '';
    batchNumber.value = '';
    productionDate.value = '';
    expiryDate.value = '';

    // 重置供应商信息
    supplierId.value = null;
    supplierName.value = '';
    supplierPhone.value = '';

    // 重置 TextEditingController
    quantityController.clear();
    unitController.clear();
    voucherNumberController.clear();
    inspectorController.clear();
    storageConditionsController.clear();

    // 重置只读字段的 TextEditingController
    foodCodeController.clear();
    specificationController.clear();
    manufacturerController.clear();
    batchNumberController.clear();
    productionDateController.clear();
    expiryDateController.clear();
    supplierPhoneController.clear();

    attachments.clear();
    supplierList.clear();
    foodList.clear();
    isEdit.value = false;
    isFromFoodPage.value = false;

    // 设置默认采购日期为当前日期
    final now = DateTime.now();
    form['purchaseDate'] =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // 尝试获取当前登录用户名，填充到验收人字段
    try {
      final authController = Get.find<AuthController>();
      if (authController.userInfo?.nickname != null) {
        form['inspector'] = authController.userInfo!.nickname;
        inspectorController.text = authController.userInfo!.nickname;
      } else if (authController.userInfo?.username != null) {
        form['inspector'] = authController.userInfo!.username;
        inspectorController.text = authController.userInfo!.username;
      }
    } catch (e) {
      // 如果找不到AuthController，忽略
    }
  }

  /// 从食品信息页面加载食品数据
  Future<void> _loadFoodDataFromFoodPage(Map<String, dynamic> foodData) async {
    try {
      // 填充食品信息
      form['foodId'] = foodData['id'] as int?;
      form['foodName'] = foodData['foodName'] as String?;

      // 更新响应式变量和 TextEditingController
      foodCode.value = foodData['foodCode'] as String? ?? '';
      foodCodeController.text = foodCode.value;

      specification.value = foodData['specifications'] as String? ?? '';
      specificationController.text = specification.value;

      manufacturer.value = foodData['manufacturer'] as String? ?? '';
      manufacturerController.text = manufacturer.value;

      batchNumber.value = foodData['batchNumber'] as String? ?? '';
      batchNumberController.text = batchNumber.value;

      productionDate.value = foodData['createdAt'] as String? ?? '';
      productionDateController.text = productionDate.value;

      expiryDate.value = foodData['expiresAt'] as String? ?? '';
      expiryDateController.text = expiryDate.value;

      // 设置默认采购日期为当前日期
      final now = DateTime.now();
      form['purchaseDate'] =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // 根据食品ID加载供应商列表
      if (form['foodId'] != null) {
        await _fetchSupplierListByFoodId(form['foodId'] as int);

        // 如果食品数据中有供应商ID，自动选中
        if (foodData['supplierId'] != null) {
          supplierId.value = foodData['supplierId'] as int?;
          final supplier = supplierList.firstWhereOrNull(
            (s) => s['id'] == supplierId.value,
          );
          if (supplier != null) {
            supplierName.value = supplier['name'] ?? '';
            supplierPhone.value = supplier['contactNumber'] ?? '';
            supplierPhoneController.text = supplierPhone.value;
          }
        }
      }

      // 尝试获取当前登录用户名，填充到验收人字段
      try {
        final authController = Get.find<AuthController>();
        if (authController.userInfo?.nickname != null) {
          form['inspector'] = authController.userInfo!.nickname;
          inspectorController.text = authController.userInfo!.nickname;
        } else if (authController.userInfo?.username != null) {
          form['inspector'] = authController.userInfo!.username;
          inspectorController.text = authController.userInfo!.username;
        }
      } catch (e) {
        // 如果找不到AuthController，忽略
      }
    } catch (e) {
      Get.snackbar('错误', '加载食品信息失败');
    }
  }

  /// 加载字典数据
  Future<void> _loadDictOptions() async {
    try {
      final results = await Future.wait([
        _dictController.getDictionaryOptionsMap(_dictVoucherType),
        _dictController.getDictionaryOptionsMap(_dictAcceptResult),
      ]);

      voucherTypeOptions.value = results[0];
      acceptResultOptions.value = results[1];
    } catch (e) {
      Get.snackbar('错误', '加载字典数据失败');
    }
  }

  /// 加载详情
  Future<void> _loadDetail(int id) async {
    try {
      final data = await _purchaseRepository.getPurchaseDetail(id);

      form['purchaseDate'] = data.purchaseDate;
      form['foodId'] = data.foodId;
      supplierId.value = data.supplierId;
      form['voucherType'] = data.voucherType;
      form['voucherNumber'] = data.voucherNumber;
      form['quantity'] = data.quantity;
      form['unit'] = data.unit;
      form['inspector'] = data.inspector;
      form['inspectionResult'] = data.inspectionReport;
      form['storageConditions'] = data.storageConditions;

      // 更新 TextEditingController
      voucherNumberController.text = data.voucherNumber ?? '';
      quantityController.text = data.quantity?.toString() ?? '';
      unitController.text = data.unit ?? '';
      inspectorController.text = data.inspector ?? '';
      storageConditionsController.text = data.storageConditions ?? '';

      // 加载食品信息
      if (data.foodId != null) {
        try {
          final foodDetail = await _foodRepository.getFoodDetail(data.foodId!);
          form['foodName'] = foodDetail.foodName;

          foodCode.value = foodDetail.foodCode ?? '';
          foodCodeController.text = foodCode.value;

          specification.value = foodDetail.specifications ?? '';
          specificationController.text = specification.value;

          manufacturer.value = foodDetail.manufacturer ?? '';
          manufacturerController.text = manufacturer.value;

          batchNumber.value = foodDetail.batchNumber ?? '';
          batchNumberController.text = batchNumber.value;

          productionDate.value = foodDetail.createdAt ?? '';
          productionDateController.text = productionDate.value;

          expiryDate.value = foodDetail.expiresAt ?? '';
          expiryDateController.text = expiryDate.value;

          foodList.add({
            'id': data.foodId,
            'name': form['foodName'],
            'code': foodCode.value,
          });

          // 加载该食品的供应商列表
          await _fetchSupplierListByFoodId(data.foodId!);
        } catch (e) {
          // 如果获取食品详情失败，使用传入的数据
          form['foodName'] = data.foodName ?? '';
        }
      }

      // 加载供应商信息
      if (data.supplierId != null) {
        final supplier = supplierList.firstWhereOrNull(
          (s) => s['id'] == data.supplierId,
        );
        if (supplier != null) {
          supplierName.value = supplier['name'];
          supplierPhone.value = supplier['contactNumber'] ?? '';
          supplierPhoneController.text = supplierPhone.value;
        } else {
          supplierName.value = data.supplierName ?? '';
          supplierPhone.value = '';
          supplierPhoneController.clear();
          supplierList.add({
            'id': data.supplierId,
            'name': supplierName.value,
            'contactNumber': '',
          });
        }
      }

      // 加载附件
      if (data.attachments != null && data.attachments!.isNotEmpty) {
        attachments.clear();
        for (var attachment in data.attachments!) {
          attachments.add({
            'fileId': attachment.fileId,
            'fileUrl': attachment.fileUrl,
          });
        }
      }
    } catch (e) {
      Get.snackbar('错误', '加载进货台账详情失败');
      Get.back();
    }
  }

  /// 选择采购日期
  Future<void> selectPurchaseDate(BuildContext context) async {
    CommonDatePicker.showDatePicker(
      context: context,
      initialDate:
          CommonDatePicker.parseDate(form['purchaseDate']) ?? DateTime.now(),
      minDate: minDate,
      maxDate: maxDate,
      onConfirm: (selectedDate) {
        form['purchaseDate'] = CommonDatePicker.formatDate(selectedDate);
        // 触发字段校验
        validateField('purchaseDate');
      },
    );
  }

  /// 加载食品列表
  Future<void> fetchFoodList({bool isLoadMore = false}) async {
    if (foodLoading.value) return;
    foodLoading.value = true;
    try {
      final res = await _foodRepository.getFoodList(
        pageNum: foodPageNum,
        pageSize: foodPageSize,
        foodName: foodSearchName.isEmpty ? null : foodSearchName,
      );

      final mapped = res.list
          .map(
            (item) => {
              'id': item.id,
              'name': item.foodName,
              'code': item.foodCode ?? '',
            },
          )
          .toList();

      if (isLoadMore) {
        foodList.addAll(mapped);
      } else {
        foodList.value = mapped;
      }

      foodTotal.value = res.total;
      foodFinished.value = !res.hasMore || foodList.length >= foodTotal.value;
    } catch (e) {
      Get.snackbar('错误', '获取食品列表失败');
    } finally {
      foodLoading.value = false;
    }
  }

  void handleFoodPickerOpen() {
    if (isFromFoodPage.value) return;
    foodSearchName = '';
    foodPageNum = 1;
    foodFinished.value = false;
    fetchFoodList();
  }

  void handleFoodPickerSearch(String keyword) {
    foodSearchName = keyword.trim();
    foodPageNum = 1;
    foodFinished.value = false;
    fetchFoodList();
  }

  /// 打开食品选择器
  Future<void> openFoodSelector() async {
    if (isFromFoodPage.value) return;

    await Get.toNamed(
      Routes.COMMON_SELECTOR,
      arguments: {
        'title': '选择食品',
        'isMultiSelect': false,
        'dataList': [], // 空列表，由 onLoadData 动态加载
        'selectedIds': form['foodId'] != null ? [form['foodId']] : [],
        'onLoadData': () async {
          // 动态加载食品列表
          try {
            await fetchFoodList();
            return foodList.toList();
          } catch (e) {
            return [];
          }
        },
        'onConfirm': (List<Map<String, dynamic>> selected) async {
          if (selected.isNotEmpty) {
            final food = selected.first;
            form['foodId'] = food['id'];
            form['foodName'] = food['name'] ?? '';

            // 获取食品详情
            try {
              final detail = await _foodRepository.getFoodDetail(
                food['id'] as int,
              );
              // 保存食品详情，供提交时判断 source 使用
              foodDetail.value = detail;

              foodCode.value = detail.foodCode ?? '';
              foodCodeController.text = foodCode.value;

              specification.value = detail.specifications ?? '';
              specificationController.text = specification.value;

              manufacturer.value = detail.manufacturer ?? '';
              manufacturerController.text = manufacturer.value;

              batchNumber.value = detail.batchNumber ?? '';
              batchNumberController.text = batchNumber.value;

              productionDate.value = detail.createdAt ?? '';
              productionDateController.text = productionDate.value;

              expiryDate.value = detail.expiresAt ?? '';
              expiryDateController.text = expiryDate.value;

              // 清空供应商选择
              supplierId.value = null;
              supplierName.value = '';
              supplierPhone.value = '';
              supplierPhoneController.clear();

              // 加载该食品的供应商列表
              await _fetchSupplierListByFoodId(food['id'] as int);
            } catch (e) {
              Get.snackbar('错误', '获取食品详情失败');
            }
          }
        },
      },
    );
  }

  /// 根据食品ID获取供应商列表（新方法，使用API）
  Future<void> _fetchSupplierListByFoodId(int foodId) async {
    if (supplierLoading.value) return;
    supplierLoading.value = true;
    try {
      final suppliers = await _purchaseRepository.getFoodSuppliers(foodId);

      final mapped = suppliers
          .map(
            (item) => {
              'id': item['id'] ?? item['supplierId'],
              'name': item['name'] ?? item['supplierName'] ?? '',
              'contactNumber': item['contactNumber'] ?? item['phone'] ?? '',
            },
          )
          .toList();

      supplierList.value = mapped;
      supplierTotal.value = mapped.length;
      supplierFinished.value = true;
    } catch (e) {
      // 如果API调用失败，尝试使用通用供应商列表
      await _fetchSupplierListByFoodLegacy(foodId);
    } finally {
      supplierLoading.value = false;
    }
  }

  /// 根据食品ID获取供应商列表（旧方法，使用通用供应商列表）
  Future<void> _fetchSupplierListByFoodLegacy(
    int foodId, {
    bool isLoadMore = false,
  }) async {
    if (supplierLoading.value) return;
    supplierLoading.value = true;
    try {
      final res = await _supplierRepository.getSupplierList(
        pageNum: supplierPageNum,
        pageSize: supplierPageSize,
      );

      final mapped = res.list
          .map(
            (item) => {
              'id': item.id,
              'name': item.name,
              'contactNumber': item.contactNumber ?? '',
            },
          )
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
      supplierList.value = [];
    } finally {
      supplierLoading.value = false;
    }
  }

  void handleSupplierPickerOpen() {
    if (form['foodId'] == null) {
      Get.snackbar('提示', '请先选择食品');
      return;
    }
    supplierPageNum = 1;
    supplierFinished.value = false;
    _fetchSupplierListByFoodId(form['foodId'] as int);
  }

  /// 打开供应商选择器
  Future<void> openSupplierSelector() async {
    if (form['foodId'] == null) {
      Get.snackbar('提示', '请先选择食品');
      return;
    }

    await Get.toNamed(
      Routes.COMMON_SELECTOR,
      arguments: {
        'title': '选择供应商',
        'isMultiSelect': false,
        'dataList': supplierList.toList(),
        'selectedIds': supplierId.value != null ? [supplierId.value] : [],
        'onConfirm': (List<Map<String, dynamic>> selected) {
          if (selected.isNotEmpty) {
            final supplier = selected.first;
            supplierId.value = supplier['id'];
            supplierName.value = supplier['name'] ?? '';
            supplierPhone.value = supplier['contactNumber'] ?? '';
            supplierPhoneController.text = supplierPhone.value;
          }
        },
      },
    );
  }

  /// 选择采购凭证类型
  void selectVoucherType(BuildContext context) {
    CommonSinglePicker.show(
      context: context,
      title: '选择采购凭证类型',
      options: voucherTypeOptions,
      selectedValue: form['voucherType'],
      onConfirm: (value) {
        form['voucherType'] = value;
      },
    );
  }

  /// 上传附件
  Future<void> uploadAttachments() async {
    try {
      final List<XFile>? images = await _imagePicker.pickMultiImage();
      if (images != null && images.isNotEmpty) {
        // 检查是否超过最大数量
        final remainingCount = 8 - attachments.length;
        if (remainingCount <= 0) {
          Get.snackbar('提示', '最多上传8张图片');
          return;
        }

        final imagesToUpload = images.take(remainingCount).toList();

        // 调用批量上传接口
        final uploadedFiles = await _purchaseRepository.batchUploadImages(
          imagesToUpload,
        );

        if (uploadedFiles.isNotEmpty) {
          attachments.addAll(uploadedFiles);
          Get.snackbar('成功', '上传成功');
        } else {
          Get.snackbar('错误', '上传失败');
        }
      }
    } catch (e) {
      Get.snackbar('错误', '上传失败: $e');
    }
  }

  void removeAttachment(int index) {
    attachments.removeAt(index);
  }

  /// 提交表单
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

    if (form['quantity'] == null || form['quantity'].toString().isEmpty) {
      formErrors['quantity'] = '请输入采购数量';
      hasError = true;
    } else {
      final quantity = double.tryParse(form['quantity'].toString());
      if (quantity == null || quantity <= 0) {
        formErrors['quantity'] = '请输入有效的采购数量';
        hasError = true;
      }
    }

    if (hasError) {
      Get.snackbar('提示', '请填写完整的表单信息');
      return;
    }

    try {
      submitting.value = true;

      final purchaseId = isEdit.value ? int.tryParse(Get.arguments?.toString() ?? '') : null;
      final isAutoProduced = foodDetail.value?.source?.toString() == '1';
      
      final purchaseModel = PurchaseModel(
        id: purchaseId,
        purchaseDate: form['purchaseDate'],
        foodId: form['foodId'] as int?,
        foodCode: foodCode.value,
        supplierId: isAutoProduced ? null : (supplierId.value ?? form['supplierId'] as int?),
        voucherType: form['voucherType']?.toString(),
        voucherNumber: form['voucherNumber'],
        quantity: double.tryParse(form['quantity'].toString()),
        unit: form['unit'],
        inspector: form['inspector'],
        inspectionReport: form['inspectionResult']?.toString(),
        storageConditions: form['storageConditions'],
        attachments: attachments.isNotEmpty
            ? attachments
                  .map(
                    (a) => Attachment(
                      fileId: a['fileId'] as int?,
                      fileUrl: a['fileUrl'] as String? ?? '',
                    ),
                  )
                  .toList()
            : null,
      );

      if (isEdit.value) {
        await _purchaseRepository.updatePurchase(purchaseModel);
        submitting.value = false;

        // 设置刷新标志
        if (Get.isRegistered<PurchaseDetailController>()) {
          final detailController = Get.find<PurchaseDetailController>();
          detailController.fetchPurchaseDetail();
          detailController.needRefreshList = true;
        }
        
        Get.back(result: true);
        await Future.delayed(const Duration(milliseconds: 100));
        ToastUtil.success('修改成功');
      } else {
        await _purchaseRepository.createPurchase(purchaseModel);
        submitting.value = false;
        
        // 设置刷新标志
        needRefreshList = true;

        // 如果是从食品详情页进来的，新增成功后应该进入进货台账列表页
        if (isFromFoodPage.value) {
          Get.offNamed('/business/purchase-ledger');
          await Future.delayed(const Duration(milliseconds: 100));
          ToastUtil.success('新增成功');
        } else {
          // 否则正常返回列表页并刷新
          await ToastUtil.successAndBack('新增成功');
        }
      }
    } on ApiException catch (e) {
      submitting.value = false;
      Get.snackbar('错误', e.message);
    } catch (e) {
      submitting.value = false;
      Get.snackbar('错误', '保存失败: $e');
    }
  }

  String getSupplierHint() {
    if (form['foodId'] == null) {
      return '请先选择食品';
    }
    return '请选择供应商';
  }
}
