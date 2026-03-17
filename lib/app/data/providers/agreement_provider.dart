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

    // 打印请求参数
    print('📄 [协议接口] 请求参数:');
    print('   - agreementType: $agreementType');
    print('   - version: $version');
    print('   - appCode: ${appCode ?? 'smart_food_safety_wisdom'}');
    print('   - 完整参数: $queryParams');

    // DioClient.get() 已经自动解析并返回 data 字段的内容
    final data = await _dioClient.get(
      '/system/app-agreement/version',
      queryParameters: queryParams,
    );

    print('📄 [协议接口] 响应成功');
    print('   - 响应数据类型: ${data.runtimeType}');

    // data 已经是 Map<String, dynamic>，直接传给 fromJson
    return AgreementModel.fromJson(data as Map<String, dynamic>);
  }
}
