import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../modules/dictionary/index.dart';
import '../../../../widgets/index.dart';

class EnterpriseInfoTab extends StatefulWidget {
  final SupplierModel enterprise;

  const EnterpriseInfoTab({super.key, required this.enterprise});

  @override
  State<EnterpriseInfoTab> createState() => _EnterpriseInfoTabState();
}

class _EnterpriseInfoTabState extends State<EnterpriseInfoTab> {
  final DictionaryController _dictController = Get.find<DictionaryController>();
  Map<String, String> _dictLabels = {};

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
      ]);

      final labels = <String, String>{};

      for (var options in results) {
        for (var opt in options) {
          labels[opt['value'].toString()] = opt['label'] as String;
        }
      }

      setState(() {
        _dictLabels = labels;
      });
    } catch (e) {
      // 忽略错误
    }
  }

  String _getDictLabel(String? value) {
    if (value == null || value.isEmpty) return '-';
    return _dictLabels[value] ?? value;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(AppConstants.spacingMedium),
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
              _buildInfoRow('登记状态', widget.enterprise.registerStatus),
              _buildInfoRow('许可证号', widget.enterprise.licenseNumber),
              _buildInfoRow('许可有效期', widget.enterprise.licenseExpireDate),
              _buildInfoRow('主体类型', widget.enterprise.subjectType),
              _buildInfoRow(
                '企业分类',
                _getDictLabel(widget.enterprise.enterpriseCategory),
              ),
              _buildInfoRow(
                '企业状态',
                _getDictLabel(widget.enterprise.enterpriseStatus),
              ),
              _buildInfoRow('风险等级', widget.enterprise.riskLevel),
              _buildInfoRow(
                '注册资本',
                widget.enterprise.registeredCapital != null
                    ? '${widget.enterprise.registeredCapital} 万元'
                    : null,
              ),
              _buildInfoRow('是否清真', widget.enterprise.isHalal == 1 ? '是' : '否'),
              _buildInfoRow('食品类别', widget.enterprise.foodCategory),
              _buildInfoRow('经营业态', widget.enterprise.businessFormat),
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
      margin: EdgeInsets.only(bottom: AppConstants.spacingMedium),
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
            padding: EdgeInsets.only(
              left: AppConstants.spacingMedium,
              top: AppConstants.spacingMedium,
              bottom: AppConstants.spacingXSmall,
            ),
            child: SectionTitle(title: title),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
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
      padding: EdgeInsets.symmetric(vertical: AppConstants.spacingSmall),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFFF1F6FF), width: 1),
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
      margin: EdgeInsets.only(bottom: AppConstants.spacingMedium),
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
            padding: EdgeInsets.only(
              left: AppConstants.spacingMedium,
              top: AppConstants.spacingMedium,
              bottom: AppConstants.spacingXSmall,
            ),
            child: SectionTitle(title: '证照信息'),
          ),
          Padding(
            padding: EdgeInsets.all(AppConstants.spacingMedium),
            child: Column(
              children: certificates.map((cert) {
                return Container(
                  margin: EdgeInsets.only(bottom: AppConstants.spacingMedium),
                  padding: EdgeInsets.all(AppConstants.spacingMedium),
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
                        SizedBox(height: AppConstants.spacingMedium),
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
                        SizedBox(height: AppConstants.spacingMedium),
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
      // 过滤掉空对象或无效的证照数据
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

    return _dictLabels[typeStr] ?? typeStr;
  }
}
