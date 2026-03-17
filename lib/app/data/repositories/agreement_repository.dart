import 'package:package_info_plus/package_info_plus.dart';
import '../providers/agreement_provider.dart';
import '../models/agreement_model.dart';

/// 协议仓库
class AgreementRepository {
  final AgreementProvider _provider = AgreementProvider();

  /// 获取应用版本号
  Future<String> _getAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final version = packageInfo.version;

      // 打印版本信息
      print('📱 [APP版本信息]');
      print('   - appName: ${packageInfo.appName}');
      print('   - packageName: ${packageInfo.packageName}');
      print('   - version: $version');
      print('   - buildNumber: ${packageInfo.buildNumber}');

      return version;
    } catch (e) {
      // 如果获取失败，使用固定版本号
      print('⚠️ [版本获取失败] 使用固定版本号: 1.0.0');
      print('   错误信息: $e');
      return '1.0.0';
    }
  }

  /// 获取用户协议
  Future<AgreementModel> getUserAgreement() async {
    final version = await _getAppVersion();
    return _provider.getAgreementByVersion(
      agreementType: 'user_agreement',
      version: version,
    );
  }

  /// 获取隐私政策
  Future<AgreementModel> getPrivacyPolicy() async {
    final version = await _getAppVersion();
    return _provider.getAgreementByVersion(
      agreementType: 'privacy_policy',
      version: version,
    );
  }

  /// 根据类型获取协议（通用方法）
  Future<AgreementModel> getAgreementByType(String agreementType) async {
    final version = await _getAppVersion();
    return _provider.getAgreementByVersion(
      agreementType: agreementType,
      version: version,
    );
  }
}
