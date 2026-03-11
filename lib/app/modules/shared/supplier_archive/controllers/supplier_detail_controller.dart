import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/supplier_repository.dart';
import '../../../shared/supplier_archive/controllers/supplier_archive_controller.dart';

class SupplierDetailController extends GetxController {
  final SupplierRepository _repository = SupplierRepository();

  final supplierDetail = Rxn<SupplierModel>();
  final isLoading = false.obs;
  final currentTabIndex = 0.obs;

  late int supplierId;
  late bool readOnly;

  @override
  void onInit() {
    super.onInit();
    // 支持两种参数格式：直接传 int 或传 Map
    final args = Get.arguments;
    print('供应商详情: 接收到的参数=$args, 类型=${args.runtimeType}');

    if (args is Map) {
      supplierId = args['supplierId'] as int? ?? 0;
      readOnly = args['readOnly'] as bool? ?? false;
      print('供应商详情: Map格式 - supplierId=$supplierId, readOnly=$readOnly');
    } else {
      supplierId = args as int? ?? 0;
      readOnly = false;
      print('供应商详情: Int格式 - supplierId=$supplierId');
    }

    if (supplierId > 0) {
      fetchSupplierDetail();
    } else {
      print('供应商详情: supplierId无效($supplierId)，不调用接口');
    }
  }

  Future<void> fetchSupplierDetail() async {
    isLoading.value = true;
    try {
      final detail = await _repository.getSupplierDetail(supplierId);
      supplierDetail.value = detail;
    } catch (e) {
      Get.snackbar('错误', '获取供应商详情失败: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSupplier() async {
    try {
      await _repository.deleteSupplier(supplierId);
      // 删除成功，返回到列表页
      Get.until((route) => route.settings.name == '/shared/supplier-archive');
      // 获取列表页控制器并刷新
      try {
        final listController = Get.find<SupplierArchiveController>();
        listController.fetchSupplierList(isRefresh: true);
      } catch (e) {
        print('获取列表控制器失败: $e');
      }
      // 显示成功提示
      Future.delayed(const Duration(milliseconds: 50), () {
        if (Get.context != null) {
          BrnToast.show('删除成功', Get.context!);
        }
      });
    } on ApiException catch (e) {
      // 删除失败，显示错误信息，不跳转页面
      BrnToast.show(e.message, Get.context!);
    } catch (e) {
      // 其他错误，显示通用错误信息，不跳转页面
      BrnToast.show('删除失败，请稍后重试', Get.context!);
    }
  }

  void onTabChange(int index) {
    currentTabIndex.value = index;
  }
}
