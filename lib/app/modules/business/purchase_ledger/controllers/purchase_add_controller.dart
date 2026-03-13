import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../widgets/index.dart';
import '../../../dictionary/index.dart';
import '../../../../data/repositories/food_repository.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../../data/repositories/purchase_repository.dart';
import '../../../../data/models/purchase_model.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../routes/app_pages.dart';

/// 进货台账新增/修改控制器
class PurchaseAddController extends GetxController {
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
    'foodCode': '',
    'specification': '',
    'manufacturer': '',
    'batchNumber': '',
    'productionDate': '',
    'expiryDate': '',
    'supplierId': null,
    'supplierName': '',
    'supplierPhone': '',
    'voucherType': null,
    'voucherNumber': '',
    'quantity': null,
    'unit': '',
    'inspector': '',
    'inspectionResult': null,
    'storageConditions': '',
  }.obs;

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
  final isSelfProduced = false.obs;
  final isSupplierDisabled = true.obs;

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

    _loadDictOptions();
    final args = Get.arguments;
    if (args != null && args is int) {
      isEdit.value = true;
      _loadDetail(args);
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
      form['supplierId'] = data.supplierId;
      form['voucherType'] = data.voucherType;
      form['voucherNumber'] = data.voucherNumber ?? '';
      form['quantity'] = data.quantity;
      form['unit'] = data.unit ?? '';
      form['inspector'] = data.inspector ?? '';
      form['inspectionResult'] = data.inspectionReport;
      form['storageConditions'] = data.storageConditions ?? '';

      // 加载食品信息
      if (data.foodId != null) {
        try {
          final foodDetail = await _foodRepository.getFoodDetail(data.foodId!);
          form['foodName'] = foodDetail.foodName ?? '';
          form['foodCode'] = foodDetail.foodCode ?? '';
          form['specification'] = foodDetail.specification ?? '';
          form['manufacturer'] = foodDetail.manufacturer ?? '';
          form['batchNumber'] = foodDetail.batchNumber ?? '';
          form['productionDate'] = foodDetail.createdAt ?? '';
          form['expiryDate'] = foodDetail.expiresAt ?? '';

          foodList.add({
            'id': data.foodId,
            'name': form['foodName'],
            'code': form['foodCode'],
          });

          // 加载该食品的供应商列表
          await _fetchSupplierListByFood(data.foodId!);
        } catch (e) {
          form['foodName'] = data.foodName ?? '';
        }
      }

      // 加载供应商信息
      if (data.supplierId != null) {
        final supplier = supplierList.firstWhereOrNull(
          (s) => s['id'] == data.supplierId,
        );
        if (supplier != null) {
          form['supplierName'] = supplier['name'];
          form['supplierPhone'] = supplier['contactNumber'] ?? '';
        } else {
          form['supplierName'] = data.supplierName ?? '';
          supplierList.add({
            'id': data.supplierId,
            'name': form['supplierName'],
            'contactNumber': '',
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
        formErrors.remove('purchaseDate');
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

    await fetchFoodList();
    await Get.toNamed(
      Routes.COMMON_SELECTOR,
      arguments: {
        'title': '选择食品',
        'isMultiSelect': false,
        'dataList': foodList,
        'selectedIds': form['foodId'] != null ? [form['foodId']] : [],
        'onConfirm': (List<Map<String, dynamic>> selected) async {
          if (selected.isNotEmpty) {
            final food = selected.first;
            form['foodId'] = food['id'];
            form['foodName'] = food['name'] ?? '';

            // 获取食品详情
            try {
              final foodDetail = await _foodRepository.getFoodDetail(
                food['id'] as int,
              );
              form['foodCode'] = foodDetail.foodCode ?? '';
              form['specification'] = foodDetail.specification ?? '';
              form['manufacturer'] = foodDetail.manufacturer ?? '';
              form['batchNumber'] = foodDetail.batchNumber ?? '';
              form['productionDate'] = foodDetail.createdAt ?? '';
              form['expiryDate'] = foodDetail.expiresAt ?? '';

              // 加载该食品的供应商列表
              await _fetchSupplierListByFood(food['id'] as int);
            } catch (e) {
              Get.snackbar('错误', '获取食品详情失败');
            }
          }
        },
      },
    );
  }

  /// 根据食品ID获取供应商列表
  Future<void> _fetchSupplierListByFood(
    int foodId, {
    bool isLoadMore = false,
  }) async {
    if (supplierLoading.value) return;
    supplierLoading.value = true;
    try {
      // 这里需要调用根据食品ID获取供应商列表的API
      // 暂时使用普通供应商列表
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

      // 判断是否为自产食品
      isSelfProduced.value = supplierList.isEmpty;
      isSupplierDisabled.value = supplierList.isEmpty;
    } catch (e) {
      supplierList.value = [];
      isSelfProduced.value = true;
      isSupplierDisabled.value = true;
    } finally {
      supplierLoading.value = false;
    }
  }

  void handleSupplierPickerOpen() {
    if (form['foodId'] == null) {
      Get.snackbar('提示', '请先选择食品');
      return;
    }
    if (isSelfProduced.value) {
      Get.snackbar('提示', '自产食品无需选择供应商');
      return;
    }
    supplierPageNum = 1;
    supplierFinished.value = false;
    _fetchSupplierListByFood(form['foodId'] as int);
  }

  /// 打开供应商选择器
  Future<void> openSupplierSelector() async {
    if (form['foodId'] == null) {
      Get.snackbar('提示', '请先选择食品');
      return;
    }
    if (isSelfProduced.value) {
      Get.snackbar('提示', '自产食品无需选择供应商');
      return;
    }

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
            form['supplierPhone'] = supplier['contactNumber'] ?? '';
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
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        for (var image in images.take(8 - attachments.length)) {
          attachments.add({'fileUrl': image.path, 'fileId': null});
        }
        Get.snackbar('成功', '上传成功');
      }
    } catch (e) {
      Get.snackbar('错误', '上传失败');
    }
  }

  void removeAttachment(int index) {
    attachments.removeAt(index);
  }

  /// 提交表单
  Future<void> handleSubmit() async {
    // 清除之前的错误
    formErrors.clear();

    // 验证表单
    bool hasError = false;

    if (form['foodId'] == null) {
      formErrors['foodId'] = '请选择食品';
      hasError = true;
    }

    if (form['purchaseDate'] == null) {
      formErrors['purchaseDate'] = '请选择采购日期';
      hasError = true;
    }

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

      final purchaseModel = PurchaseModel(
        id: isEdit.value ? int.tryParse(Get.arguments?.toString() ?? '') : null,
        purchaseDate: form['purchaseDate'],
        foodId: form['foodId'] as int?,
        foodName: form['foodName'],
        supplierId: form['supplierId'] as int?,
        supplierName: form['supplierName'],
        voucherType: form['voucherType']?.toString(),
        voucherNumber: form['voucherNumber'],
        quantity: double.tryParse(form['quantity'].toString()),
        unit: form['unit'],
        inspector: form['inspector'],
        inspectionReport: form['inspectionResult']?.toString(),
        remark: form['storageConditions'],
        batchNumber: form['batchNumber'],
        productionDate: form['productionDate'],
        expiryDate: form['expiryDate'],
      );

      if (isEdit.value) {
        await _purchaseRepository.updatePurchase(purchaseModel);
      } else {
        await _purchaseRepository.createPurchase(purchaseModel);
      }

      submitting.value = false;

      // 统一处理保存成功后的提示与返回
      await ToastUtil.successAndBack(isEdit.value ? '修改成功' : '新增成功');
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
    if (isSelfProduced.value) {
      return '自产食品';
    }
    return '请选择供应商';
  }
}
