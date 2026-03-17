import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../data/models/purchase_model.dart';
import '../../../../data/repositories/purchase_repository.dart';
import '../../../../core/network/api_exception.dart';
import '../../../dictionary/index.dart';
import 'purchase_ledger_controller.dart';

/// 进货台账详情控制器
class PurchaseDetailController extends GetxController {
  final PurchaseRepository _repository = PurchaseRepository();
  final DictionaryController _dictController = Get.find<DictionaryController>();

  final purchaseDetail = Rxn<PurchaseModel>();
  final isLoading = false.obs;
  final voucherTypeLabel = ''.obs;
  late int purchaseId;

  // 标记是否需要刷新列表页
  bool needRefreshList = false;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args is int) {
      purchaseId = args;
      fetchPurchaseDetail();
    }
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> fetchPurchaseDetail() async {
    isLoading.value = true;
    try {
      final data = await _repository.getPurchaseDetail(purchaseId);
      purchaseDetail.value = data;

      // 转换采购凭证类型
      if (data.voucherType != null && data.voucherType!.isNotEmpty) {
        voucherTypeLabel.value =
            await _dictController.getDictionaryLabel(
              'VOUCHER_TYPE',
              data.voucherType!,
            ) ??
            data.voucherType!;
      } else {
        voucherTypeLabel.value = '';
      }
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
      // 删除成功后跳转到列表页面
      Get.offNamed('/business/purchase-ledger');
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

  void backWithRefresh() {
    Get.back(result: needRefreshList);
  }

  void editPurchase() {
    Get.toNamed('/business/purchase-add', arguments: purchaseId);
  }
}
