import 'package:package_info_plus/package_info_plus.dart';
import '../../core/utils/app_logger.dart';
import '../providers/agreement_provider.dart';
import '../models/agreement_model.dart';

/// 协议仓库
class AgreementRepository {
  final AgreementProvider _provider = AgreementProvider();

  /// 获取应用版本号
  Future<String> _getAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e, stackTrace) {
      AppLogger.w('版本获取失败，使用固定版本号: 1.0.0');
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
