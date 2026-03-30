import '../../core/network/dio_client.dart';
import '../models/agreement_model.dart';

/// 协议数据提供者
class AgreementProvider {
  final DioClient _dioClient = DioClient.instance;

  /// 根据协议类型与版本获取协议内容
  /// GET /system/app-agreement/version
  Future<AgreementModel> getAgreementByVersion({
    required String agreementType,
    String? version,
    String? appCode,
  }) async {
    final queryParams = {
      'agreementType': agreementType,
      'version': version,
      'appCode': appCode ?? 'smart_food_safety_wisdom',
    };

    final data = await _dioClient.get(
      '/system/app-agreement/version',
      queryParameters: queryParams,
    );

    return AgreementModel.fromJson(data as Map<String, dynamic>);
  }
}
