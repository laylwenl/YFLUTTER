import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../data/models/purchase_model.dart';
import '../../../../data/repositories/purchase_repository.dart';
import '../../../../core/network/api_exception.dart';

/// 进货台账详情控制器
class PurchaseDetailController extends GetxController {
  final PurchaseRepository _repository = PurchaseRepository();

  final purchaseDetail = Rxn<PurchaseModel>();
  final isLoading = false.obs;
  late int purchaseId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args is int) {
      purchaseId = args;
      fetchPurchaseDetail();
    }
  }

  Future<void> fetchPurchaseDetail() async {
    isLoading.value = true;
    try {
      final data = await _repository.getPurchaseDetail(purchaseId);
      purchaseDetail.value = data;
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取进货台账详情失败');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deletePurchase() async {
    try {
      await _repository.deletePurchase(purchaseId);
      Get.snackbar('成功', '删除成功');
      Future.delayed(const Duration(milliseconds: 500), () {
        Get.back(result: true);
      });
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '删除失败');
    }
  }

  void showDeleteDialog() {
    BrnDialogManager.showConfirmDialog(
      Get.context!,
      title: '删除确认',
      message: '确定要删除该进货台账吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () {
        Get.back();
        deletePurchase();
      },
      onCancel: () {
        Get.back();
      },
    );
  }

  void editPurchase() {
    Get.toNamed(
      '/business/purchase-add',
      arguments: purchaseId,
    )?.then((result) {
      if (result == true) {
        fetchPurchaseDetail();
      }
    });
  }
}
