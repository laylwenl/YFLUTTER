import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_coding_archiving/app/routes/app_pages.dart';
import '../../../../widgets/index.dart';
import '../../../dictionary/index.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../../data/repositories/enterprise_repository.dart';
import '../../../../data/repositories/food_repository.dart';
import '../../../../data/models/food_model.dart';
import '../../../../core/network/api_exception.dart';

class FoodAddController extends GetxController {
  final ImagePicker _imagePicker = ImagePicker();
  final DictionaryController _dictController = Get.find<DictionaryController>();
  final SupplierRepository _supplierRepository = Get.find<SupplierRepository>();
  final EnterpriseRepository _enterpriseRepository = EnterpriseRepository();
  final FoodRepository _foodRepository = Get.find<FoodRepository>();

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

  // 表单错误提示
  final formErrors = <String, String>{}.obs;

  String supplierSearchName = '';
  int supplierPageNum = 1;
  final supplierPageSize = 10;
  String enterpriseSearchName = '';
  int enterprisePageNum = 1;
  final enterprisePageSize = 10;
  late DateTime minDate;
  late DateTime maxDate;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    minDate = DateTime(now.year - 50, 1, 1);
    maxDate = DateTime(now.year + 50, 12, 31);

    // 初始化时供应商字段为禁用状态(因为食品来源未选择)
    isSupplierDisabled.value = true;

    _loadDictOptions();
    final args = Get.arguments;
    if (args != null && args is String) {
      isEdit.value = true;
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
      },
    );
  }

  // 选择食品来源
  void selectSource(BuildContext context) {
    CommonSinglePicker.show(
      context: context,
      title: '选择食品来源',
      options: sourceOptions,
      selectedValue: form['source'],
      onConfirm: (value) {
        form['source'] = value;
        if (value.toString() == '1') {
          // 选择自产
          form['supplierId'] = null;
          form['supplierName'] = '';
          isSupplierDisabled.value = true;
        } else {
          // 选择供应商
          isSupplierDisabled.value = false;
        }
        form.refresh(); // 手动触发更新
      },
    );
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

  void removeCooperativeEnterprise(int id) {
    cooperativeEnterprises.removeWhere((e) => (e['id'] as num).toInt() == id);
    detailEnterpriseIds.removeWhere((x) => x == id);
  }

  Future<void> uploadInspectionReport() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        form['inspectionReportUrl'] = image.path;
        Get.snackbar('成功', '上传成功');
      }
    } catch (e) {
      Get.snackbar('错误', '上传失败');
    }
  }

  Future<void> uploadAttachments() async {
    try {
      final List<XFile>? images = await _imagePicker.pickMultiImage();
      if (images != null && images.isNotEmpty) {
        for (var image in images.take(10)) {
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

  Future<void> handleSubmit() async {
    // 清除之前的错误
    formErrors.clear();

    // 验证表单
    bool hasError = false;

    if ((form['foodName'] ?? '').toString().isEmpty) {
      formErrors['foodName'] = '填项不能为空';
      hasError = true;
    }

    if ((form['manufacturer'] ?? '').toString().isEmpty) {
      formErrors['manufacturer'] = '填项不能为空';
      hasError = true;
    }

    if ((form['batchNumber'] ?? '').toString().isEmpty) {
      formErrors['batchNumber'] = '填项不能为空';
      hasError = true;
    }

    if (form['createdAt'] == null) {
      formErrors['createdAt'] = '请选择生产日期';
      hasError = true;
    }

    if (form['category'] == null) {
      formErrors['category'] = '请选择类别';
      hasError = true;
    }

    if (form['source'] == null) {
      formErrors['source'] = '请选择食品来源';
      hasError = true;
    }

    if (isSupplierSourceSelected() && form['supplierId'] == null) {
      formErrors['supplier'] = '请选择供应商';
      hasError = true;
    }

    if (isMeatCategory.value &&
        (form['inspectionReportNo'] ?? '').toString().isEmpty) {
      formErrors['inspectionReportNo'] = '肉制品必须填写检验报告编号';
      hasError = true;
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

      // 构建 FoodModel
      final foodModel = FoodModel(
        id: isEdit.value ? int.tryParse(Get.arguments ?? '') : null,
        foodName: form['foodName'] ?? '',
        foodCode: form['foodCode'] ?? '',
        manufacturer: form['manufacturer'] ?? '',
        batchNumber: form['batchNumber'] ?? '',
        createdAt: form['createdAt'],
        category: form['category']?.toString(),
        source: form['source']?.toString(),
        supplierId: form['supplierId'] as int?,
        supplierName: form['supplierName'] ?? '',
        expiresAt: form['expiresAt'],
        specification: form['specifications'] ?? '',
        inspectionReportNo: form['inspectionReportNo'] ?? '',
        ingredients: form['ingredients'] ?? '',
        isHalal: form['isHalalUi'] == '1',
        inspectionReportUrl: form['inspectionReportUrl'] ?? '',
      );

      // 调用API
      if (isEdit.value) {
        await _foodRepository.updateFood(foodModel);
      } else {
        await _foodRepository.createFood(foodModel);
      }

      Get.snackbar('成功', isEdit.value ? '修改成功' : '新增成功');

      // 延迟返回并刷新列表
      Future.delayed(const Duration(milliseconds: 500), () {
        Get.back(result: true); // 返回 true 表示需要刷新
      });
    } on ApiException catch (e) {
      // 显示服务器返回的具体错误信息
      Get.snackbar('错误', e.message);
    } catch (e) {
      // 其他未知错误
      Get.snackbar('错误', '保存失败: $e');
    } finally {
      submitting.value = false;
    }
  }
}
