import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/agreement_model.dart';
import '../../../../data/repositories/agreement_repository.dart';

class PrivacyPolicyController extends GetxController {
  final AgreementRepository _repository = AgreementRepository();

  final agreement = Rx<AgreementModel?>(null);
  final isLoading = false.obs;
  final hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAgreement();
  }

  /// 获取隐私政策
  Future<void> fetchAgreement() async {
    print('🔄 [隐私政策] 开始获取...');
    isLoading.value = true;
    hasError.value = false;

    try {
      final result = await _repository.getPrivacyPolicy();
      agreement.value = result;
      print('✅ [隐私政策] 获取成功');
      print('   - 标题: ${result.title}');
      print('   - 版本: ${result.version}');
      print('   - 内容长度: ${result.content.length} 字符');
    } on ApiException catch (e) {
      hasError.value = true;
      print('❌ [隐私政策] API异常: ${e.message}');
      Get.snackbar('错误', e.message);
    } catch (e) {
      hasError.value = true;
      print('❌ [隐私政策] 获取失败: $e');
      Get.snackbar('错误', '获取隐私政策失败');
    } finally {
      isLoading.value = false;
    }
  }
}
