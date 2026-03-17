import 'package:get/get.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/supplier_repository.dart';
import 'supplier_archive_controller.dart';

class SupplierDetailController extends GetxController {
  final SupplierRepository _repository = SupplierRepository();
  final AuthController _authController = Get.find<AuthController>();

  final supplierDetail = Rxn<SupplierModel>();
  final isLoading = false.obs;
  final currentTabIndex = 0.obs;

  late int supplierId;
  late bool readOnly;

  // 标记是否需要刷新列表页
  bool needRefreshList = false;

  @override
  void onInit() {
    super.onInit();
    // 支持两种参数格式：直接传 int 或传 Map
    final args = Get.arguments;
    print('供应商详情: 接收到的参数=$args, 类型=${args.runtimeType}');

    if (args is Map) {
      supplierId = args['supplierId'] as int? ?? 0;
      readOnly = args['readOnly'] as bool? ?? !_authController.isBusiness;
      print('供应商详情: Map格式 - supplierId=$supplierId, readOnly=$readOnly');
    } else {
      supplierId = args as int? ?? 0;
      // 只有企业侧用户可以编辑，监管侧和超级管理员都是只读
      readOnly = !_authController.isBusiness;
      print(
        '供应商详情: Int格式 - supplierId=$supplierId, readOnly=$readOnly (企业侧=${_authController.isBusiness})',
      );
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
      // 使用统一的成功提示并返回方法，并通知列表页刷新
      await ToastUtil.successAndBack('删除成功', withResult: true);
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('删除失败，请稍后重试');
    }
  }

  void onTabChange(int index) {
    currentTabIndex.value = index;
  }

  @override
  void onClose() {
    // 如果需要刷新列表，在关闭时通知列表控制器
    if (needRefreshList) {
      print('供应商详情页控制器: onClose, 需要刷新列表');
      try {
        // 尝试获取列表控制器并刷新
        if (Get.isRegistered<SupplierArchiveController>()) {
          final listController = Get.find<SupplierArchiveController>();
          listController.fetchSupplierList(isRefresh: true);
          print('供应商详情页控制器: 已通知列表控制器刷新');
        }
      } catch (e) {
        print('供应商详情页控制器: 无法找到列表控制器: $e');
      }
    } else {
      print('供应商详情页控制器: onClose, 不需要刷新列表');
    }
    super.onClose();
  }
}
