import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/agreement_model.dart';
import '../../../../data/repositories/agreement_repository.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/toast_util.dart';

class UserAgreementController extends GetxController {
  final AgreementRepository _repository = AgreementRepository();

  final agreement = Rx<AgreementModel?>(null);
  final isLoading = false.obs;
  final hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAgreement();
  }

  /// 获取用户协议
  Future<void> fetchAgreement() async {
    isLoading.value = true;
    hasError.value = false;

    try {
      final result = await _repository.getUserAgreement();
      agreement.value = result;
    } on ApiException catch (e) {
      hasError.value = true;
      AppLogger.e('API异常: ${e.message}');
      ToastUtil.error(e.message);
    } catch (e, stackTrace) {
      hasError.value = true;
      AppLogger.e('获取失败: $e', error: e, stackTrace: stackTrace);
      ToastUtil.error('获取用户协议失败');
    } finally {
      isLoading.value = false;
    }
  }
}
