import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../widgets/index.dart';
import '../../../dictionary/index.dart';
import '../../../../core/utils/app_logger.dart';

class SupplierInfoTab extends StatefulWidget {
  final SupplierModel supplier;

  const SupplierInfoTab({super.key, required this.supplier});

  @override
  State<SupplierInfoTab> createState() => _SupplierInfoTabState();
}

class _SupplierInfoTabState extends State<SupplierInfoTab> {
  final DictionaryController _dictController = Get.find<DictionaryController>();
  Map<String, String> _certificateTypeLabels = {};

  @override
  void initState() {
    super.initState();
    _loadCertificateTypeLabels();
  }

  Future<void> _loadCertificateTypeLabels() async {
    try {
      final options = await _dictController.getDictionaryOptionsMap(
        DictionaryTypes.ocrType,
      );
      final labels = <String, String>{};
      for (var option in options) {
        labels[option['value'] as String] = option['label'] as String;
      }
      setState(() {
        _certificateTypeLabels = labels;
      });
    } catch (e, stackTrace) {
      AppLogger.e('加载证件类型字典失败: $e', error: e, stackTrace: stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 解析证照信息
    final certificates = _parseCertificates(widget.supplier.certificates);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(
            title: '基本信息',
            children: [
              _buildInfoRow('供应商名称', widget.supplier.name),
              _buildInfoRow('统一社会信用代码', widget.supplier.creditCode),
              _buildInfoRow('联系人', widget.supplier.legalPersonName),
              _buildInfoRow('联系电话', widget.supplier.contactNumber),
              _buildInfoRow('成立日期', widget.supplier.establishedAt),
              _buildInfoRow(
                '地址',
                widget.supplier.businessAddress,
                fullWidth: true,
              ),
            ],
          ),
          // 只有当证照信息不为空时才显示
          if (certificates.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingMedium),
            _buildSection(
              title: '证照信息',
              children: [_buildCertificatesInfo(certificates)],
            ),
          ],
          SizedBox(
            height: MediaQuery.of(context).padding.bottom > 0
                ? MediaQuery.of(context).padding.bottom
                : 10,
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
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
            ),
            child: SectionTitle(title: title),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMedium,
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
        border: Border(bottom: BorderSide(color: Color(0xFFF1F6FF), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: fullWidth
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 120,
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

  Widget _buildCertificatesInfo(List<Map<String, dynamic>> certificates) {
    return Column(
      children: certificates.map((cert) {
        final certType = cert['certificateType']?.toString() ?? '';
        final certLabel = _certificateTypeLabels[certType] ?? certType;

        return Container(
          margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
          padding: const EdgeInsets.all(AppConstants.spacingMedium),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(AppConstants.spacingXSmall + 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                certLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              if (cert['imageUrl'] != null &&
                  cert['imageUrl'].toString().isNotEmpty) ...[
                const SizedBox(height: AppConstants.spacingSmall),
                GestureDetector(
                  onTap: () {
                    Get.to(
                      () => ImagePreview(imageUrl: cert['imageUrl'].toString()),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.spacingXSmall + 2,
                    ),
                    child: Image.network(
                      cert['imageUrl'].toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 100,
                          color: const Color(0xFFE0E0E0),
                          child: const Center(child: Text('图片加载失败')),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}
