import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../modules/dictionary/index.dart';
import '../../../../widgets/index.dart';

class EnterpriseInfoTab extends StatefulWidget {

  const EnterpriseInfoTab({required this.enterprise, super.key});
  final SupplierModel enterprise;

  @override
  State<EnterpriseInfoTab> createState() => _EnterpriseInfoTabState();
}

class _EnterpriseInfoTabState extends State<EnterpriseInfoTab> {
  final DictionaryController _dictController = Get.find<DictionaryController>();

  // 为每个字段使用独立的字典，避免值冲突
  Map<String, String> _enterpriseCategoryDict = {};
  Map<String, String> _enterpriseStatusDict = {};
  Map<String, String> _ocrTypeDict = {};
  Map<String, String> _registerStatusDict = {};
  Map<String, String> _riskLevelDict = {};
  Map<String, String> _foodCategoryDict = {};
  Map<String, String> _subjectTypeDict = {};

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDictLabels();
  }

  Future<void> _loadDictLabels() async {
    try {
      final results = await Future.wait([
        _dictController.getDictionaryOptionsMap(
          DictionaryTypes.enterpriseCategory,
        ),
        _dictController.getDictionaryOptionsMap(
          DictionaryTypes.enterpriseStatus,
        ),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.ocrType),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.registerStatus),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.riskLevel),
        _dictController.getDictionaryOptionsMap(DictionaryTypes.foodCategory),
        _getSubjectTypeDictionary(),
      ]);

      _enterpriseCategoryDict = _convertToMap(results[0]);
      _enterpriseStatusDict = _convertToMap(results[1]);
      _ocrTypeDict = _convertToMap(results[2]);
      _registerStatusDict = _convertToMap(results[3]);
      _riskLevelDict = _convertToMap(results[4]);
      _foodCategoryDict = _convertToMap(results[5]);
      _subjectTypeDict = _convertToMap(results[6]);

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Map<String, String> _convertToMap(List<Map<String, dynamic>> options) {
    final map = <String, String>{};
    for (var opt in options) {
      map[opt['value'].toString()] = opt['label'] as String;
    }
    return map;
  }

  Future<List<Map<String, dynamic>>> _getSubjectTypeDictionary() async {
    final enterpriseType = widget.enterprise.enterpriseType;
    final typeStr = enterpriseType.toString();

    String dictType;
    if (typeStr == '1') {
      dictType = DictionaryTypes.productionSubjectType;
    } else if (typeStr == '2') {
      dictType = DictionaryTypes.circulationEntityType;
    } else if (typeStr == '3') {
      dictType = DictionaryTypes.cateringEntityType;
    } else {
      dictType = DictionaryTypes.productionSubjectType;
    }

    return await _dictController.getDictionaryOptionsMap(dictType);
  }

  String _getLabel(Map<String, String> dict, String? value) {
    if (value == null || value.isEmpty) return '-';
    return dict[value] ?? value;
  }

  String _getFoodCategoryLabels(String? value) {
    if (value == null || value.isEmpty) return '-';

    final categories = value.split(',');
    final labels = categories
        .map((cat) => _getLabel(_foodCategoryDict, cat.trim()))
        .join('、');

    return labels.isNotEmpty ? labels : '-';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(
            title: '基本信息',
            children: [
              _buildInfoRow('企业全称', widget.enterprise.name, fullWidth: true),
              _buildInfoRow('统一社会信用代码', widget.enterprise.creditCode),
              _buildInfoRow('法定代表人', widget.enterprise.legalPersonName),
              _buildInfoRow('联系电话', widget.enterprise.contactNumber),
              _buildInfoRow('登记机关名称', widget.enterprise.registrationAuthority),
              _buildInfoRow('成立日期', widget.enterprise.establishedAt),
              _buildInfoRow(
                '登记状态',
                _getLabel(
                  _registerStatusDict,
                  widget.enterprise.registerStatus,
                ),
              ),
              _buildInfoRow('许可证号', widget.enterprise.licenseNumber),
              _buildInfoRow('许可有效期', widget.enterprise.licenseExpireDate),
              _buildInfoRow(
                '主体类型',
                _getLabel(_subjectTypeDict, widget.enterprise.subjectType),
              ),
              _buildInfoRow(
                '企业分类',
                _getLabel(
                  _enterpriseCategoryDict,
                  widget.enterprise.enterpriseCategory,
                ),
              ),
              _buildInfoRow(
                '企业状态',
                _getLabel(
                  _enterpriseStatusDict,
                  widget.enterprise.enterpriseStatus,
                ),
              ),
              _buildInfoRow(
                '风险等级',
                _getLabel(_riskLevelDict, widget.enterprise.riskLevel),
              ),
              _buildInfoRow(
                '注册资本',
                widget.enterprise.registeredCapital != null
                    ? '${widget.enterprise.registeredCapital} 万元'
                    : null,
              ),
              _buildInfoRow('是否清真', widget.enterprise.isHalal == 1 ? '是' : '否'),
              _buildInfoRow(
                '食品类别',
                _getFoodCategoryLabels(widget.enterprise.foodCategory),
              ),
              _buildInfoRow(
                '经营地址',
                widget.enterprise.businessAddress,
                fullWidth: true,
              ),
              _buildInfoRow(
                '经营范围',
                widget.enterprise.businessScope,
                fullWidth: true,
              ),
            ],
          ),
          _buildCertificatesSection(),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppConstants.spacingMedium,
              top: AppConstants.spacingMedium,
              bottom: AppConstants.spacingXSmall,
            ),
            child: SectionTitle(title: title),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMedium,
              vertical: AppConstants.spacingXSmall,
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value, {bool fullWidth = false}) {
    final displayValue = (value == null || value.isEmpty) ? '-' : value;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingSmall),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F6FF), width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: fullWidth
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
              textAlign: TextAlign.left,
            ),
          ),
          Expanded(
            child: Text(
              displayValue,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificatesSection() {
    final certificates = _parseCertificates(widget.enterprise.certificates);

    if (certificates.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(
              left: AppConstants.spacingMedium,
              top: AppConstants.spacingMedium,
              bottom: AppConstants.spacingXSmall,
            ),
            child: SectionTitle(title: '证照信息'),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              children: certificates.map((cert) {
                return Container(
                  margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
                  padding: const EdgeInsets.all(AppConstants.spacingMedium),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE5E5E5)),
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusSmall,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getCertificateTypeName(cert['certificateType']),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF323233),
                        ),
                      ),
                      if (cert['imageUrl'] != null &&
                          cert['imageUrl'].toString().isNotEmpty) ...[
                        const SizedBox(height: AppConstants.spacingMedium),
                        GestureDetector(
                          onTap: () {
                            Get.to(
                              () => ImagePreview(
                                imageUrl: cert['imageUrl'].toString(),
                              ),
                            );
                          },
                          child: SizedBox(
                            width: double.infinity,
                            child: CommonNetworkImage(
                              imageUrl: cert['imageUrl'].toString(),
                              height: 200,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusSmall,
                              ),
                              errorText: '证照图片加载失败',
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: AppConstants.spacingMedium),
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusSmall,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              '暂无图片',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF909399),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _parseCertificates(dynamic certificates) {
    if (certificates == null) return [];

    if (certificates is List) {
      return certificates
          .where((e) => e is Map<String, dynamic> && e.isNotEmpty)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    }

    return [];
  }

  String _getCertificateTypeName(dynamic certificateType) {
    if (certificateType == null) return '证照';

    final typeStr = certificateType.toString();
    if (typeStr.isEmpty) return '证照';

    return _getLabel(_ocrTypeDict, typeStr);
  }
}
