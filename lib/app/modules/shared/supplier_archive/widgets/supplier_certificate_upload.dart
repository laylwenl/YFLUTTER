import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../../../dictionary/dictionary_types.dart';
import '../../../dictionary/index.dart';
import '../../../../data/providers/supplier_provider.dart';

/// 证书信息模型
class CertificateInfo {
  String? entityName;
  String? registrationNo;
  String certificateType;
  String? entityType;
  String? legalEntityName;
  String? registeredAddress;
  String? businessScope;
  String? businessNature;
  String? registrationDate;
  String? expiryDate;
  int? status;
  String? issuer;
  String? imageUrl;

  CertificateInfo({
    this.entityName,
    this.registrationNo,
    required this.certificateType,
    this.entityType,
    this.legalEntityName,
    this.registeredAddress,
    this.businessScope,
    this.businessNature,
    this.registrationDate,
    this.expiryDate,
    this.status,
    this.issuer,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
    'entityName': entityName,
    'registrationNo': registrationNo,
    'certificateType': certificateType,
    'entityType': entityType,
    'legalEntityName': legalEntityName,
    'registeredAddress': registeredAddress,
    'businessScope': businessScope,
    'businessNature': businessNature,
    'registrationDate': registrationDate,
    'expiryDate': expiryDate,
    'status': status,
    'issuer': issuer,
    'imageUrl': imageUrl,
  };

  factory CertificateInfo.fromJson(Map<String, dynamic> json) =>
      CertificateInfo(
        entityName: json['entityName'] ?? json['companyName'],
        registrationNo: json['registrationNo'] ?? json['creditCode'],
        certificateType: json['certificateType'] ?? '',
        entityType: json['entityType'] ?? json['companyType'],
        legalEntityName: json['legalEntityName'] ?? json['legalPerson'],
        registeredAddress:
            json['registeredAddress'] ??
            json['businessAddress'] ??
            json['officeAddress'],
        businessScope: json['businessScope'],
        businessNature: json['businessNature'] ?? json['mainBusiness'],
        registrationDate: json['registrationDate'] ?? json['validFromDate'],
        expiryDate: json['expiryDate'] ?? json['validToDate'],
        status: json['status'],
        issuer: json['issuer'] ?? json['issueAuthority'],
        imageUrl: json['imageUrl'],
      );
}

/// 供应商证件上传组件
class SupplierCertificateUpload extends StatefulWidget {
  final List<CertificateInfo> certificates;
  final Function(List<CertificateInfo>) onChanged;
  final Function(Map<String, dynamic>)? onOcrResult;

  const SupplierCertificateUpload({
    super.key,
    required this.certificates,
    required this.onChanged,
    this.onOcrResult,
  });

  @override
  State<SupplierCertificateUpload> createState() =>
      SupplierCertificateUploadState();
}

class SupplierCertificateUploadState extends State<SupplierCertificateUpload> {
  final ImagePicker _picker = ImagePicker();
  final DictionaryController _dictController = Get.find<DictionaryController>();
  final SupplierProvider _supplierProvider = SupplierProvider();
  final uploadingCerts = <String, bool>{}.obs;
  final uploadedImages = <String, String>{}.obs;
  final certificateData = <String, CertificateInfo>{}.obs;
  List<Map<String, dynamic>> certificateTypes = [];

  @override
  void initState() {
    super.initState();
    _loadCertificateTypes();
    _initCertificates();
  }

  @override
  void didUpdateWidget(SupplierCertificateUpload oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.certificates != oldWidget.certificates) {
      _initCertificates();
    }
  }

  void _initCertificates() {
    uploadedImages.clear();
    certificateData.clear();

    for (var cert in widget.certificates) {
      if (cert.imageUrl != null && cert.imageUrl!.isNotEmpty) {
        uploadedImages[cert.certificateType] = cert.imageUrl!;
        certificateData[cert.certificateType] = cert;
      }
    }
  }

  Future<void> _loadCertificateTypes() async {
    try {
      final options = await _dictController.getDictionaryOptionsMap(
        DictionaryTypes.ocrType,
      );
      setState(() {
        // 定义所有6类证照类型
        const allCertTypes = [
          'business-license',
          'food-business-license',
          'food-production-license',
          'food-registration-certificate',
          'food-stall-registration-card',
          'halal-food-license',
        ];
        certificateTypes = options
            .where((opt) => allCertTypes.contains(opt['value']))
            .toList();
      });
    } catch (e) {
      print('加载证件类型失败: $e');
    }
  }

  Future<void> _handleChooseImage(String certType) async {
    _showImageSourceDialog(certType);
  }

  void _showImageSourceDialog(String certType) {
    List<BrnCommonActionSheetItem> actions = [];

    actions.add(
      BrnCommonActionSheetItem(
        '从相册选择',
        actionStyle: BrnCommonActionSheetItemStyle.normal,
      ),
    );

    actions.add(
      BrnCommonActionSheetItem(
        '拍照',
        actionStyle: BrnCommonActionSheetItemStyle.normal,
      ),
    );

    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return BrnCommonActionSheet(
          actions: actions,
          clickCallBack: (int index, BrnCommonActionSheetItem actionEle) {
            if (index == 0) {
              _pickImage(certType, ImageSource.gallery);
            } else if (index == 1) {
              _pickImage(certType, ImageSource.camera);
            }
          },
        );
      },
    );
  }

  Future<void> _pickImage(String certType, ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        await _handleUpload(image.path, certType);
      }
    } catch (e) {
      BrnToast.show('选择图片失败: $e', Get.context!);
    }
  }

  Future<void> _handleUpload(String filePath, String certType) async {
    uploadingCerts[certType] = true;
    _emitUpdate();

    // 显示加载对话框，保存 context 以便精确关闭
    BuildContext? dialogContext;

    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (context) {
        dialogContext = context; // 保存对话框的 context
        return Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text(
                    '上传中...',
                    style: TextStyle(fontSize: 16, color: Color(0xFF333333)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    try {
      // 调用 OCR 接口
      final result = await _supplierProvider.uploadBusinessLicenseOCR(
        filePath,
        certType,
      );

      print('OCR上传结果: $result');

      final fileInfo = result['fileInfo'] as Map<String, dynamic>?;
      final ocrResult = result['ocrResult'] as Map<String, dynamic>?;

      print('========== OCR 识别结果详情 ==========');
      print('fileInfo: $fileInfo');
      print('ocrResult: $ocrResult');

      if (ocrResult != null) {
        print('--- OCR 字段详情 ---');
        print('companyName: ${ocrResult['companyName']}');
        print('creditCode: ${ocrResult['creditCode']}');
        print('legalPerson: ${ocrResult['legalPerson']}');
        print('businessAddress: ${ocrResult['businessAddress']}');
        print('officeAddress: ${ocrResult['officeAddress']}');
        print('registrationDate: ${ocrResult['registrationDate']}');
        print('mainBusiness: ${ocrResult['mainBusiness']}');
        print('companyType: ${ocrResult['companyType']}');
        print('businessScope: ${ocrResult['businessScope']}');
        print('issueAuthority: ${ocrResult['issueAuthority']}');
        print('validToDate: ${ocrResult['validToDate']}');
        print(
          'standardizedValidToDate: ${ocrResult['standardizedValidToDate']}',
        );
      } else {
        print('⚠️ ocrResult 为 null，没有识别结果');
      }
      print('=====================================');

      // 获取图片URL - 优先使用 previewUrl，其次 fileUrl
      final imageUrl = fileInfo?['previewUrl'] ?? fileInfo?['fileUrl'] ?? '';
      print('图片URL: $imageUrl');

      if (imageUrl.isEmpty) {
        throw Exception('未获取到图片URL');
      }

      // 即使 OCR 识别失败，也保存图片
      final certificateInfo = CertificateInfo(
        entityName: ocrResult?['companyName'] ?? '',
        registrationNo: ocrResult?['creditCode'] ?? '',
        certificateType: certType,
        entityType:
            ocrResult?['mainBusiness'] ?? ocrResult?['companyType'] ?? '',
        legalEntityName: ocrResult?['legalPerson'] ?? '',
        registeredAddress:
            ocrResult?['businessAddress'] ?? ocrResult?['officeAddress'] ?? '',
        businessScope: ocrResult?['businessScope'] ?? '',
        businessNature: ocrResult?['mainBusiness'] ?? '',
        registrationDate: _formatDate(ocrResult?['registrationDate']),
        expiryDate: _formatDate(
          ocrResult?['validToDate'] ?? ocrResult?['standardizedValidToDate'],
        ),
        status: 1,
        issuer: ocrResult?['issueAuthority'] ?? '',
        imageUrl: imageUrl,
      );

      uploadedImages[certType] = imageUrl;
      certificateData[certType] = certificateInfo;

      print('保存的图片URL: ${uploadedImages[certType]}');
      print('证书数据: ${certificateData[certType]?.toJson()}');

      _emitUpdate();

      // 使用保存的 dialogContext 关闭对话框
      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop();
      }

      // 如果有 OCR 结果，触发回填
      if (ocrResult != null && widget.onOcrResult != null) {
        final ocrData = {
          'companyName': ocrResult['companyName'] ?? '',
          'creditCode': ocrResult['creditCode'] ?? '',
          'legalPerson': ocrResult['legalPerson'] ?? '',
          'registeredCapital': ocrResult['registeredCapital'] ?? '',
          'registrationDate':
              ocrResult['registrationDate'] ?? '', // 保持原始格式，让 controller 处理
          'issueAuthority': ocrResult['issueAuthority'] ?? '',
          'licenceNumber': ocrResult['licenceNumber'] ?? '',
          'standardizedValidToDate': _formatDate(
            ocrResult['standardizedValidToDate'] ?? ocrResult['validToDate'],
          ),
          'businessAddress':
              ocrResult['businessAddress'] ?? ocrResult['officeAddress'] ?? '',
          'businessScope':
              ocrResult['businessScope'] ?? ocrResult['mainBusiness'] ?? '',
        };
        widget.onOcrResult!(ocrData);
        BrnToast.show('证书识别成功', Get.context!);
      } else {
        BrnToast.show('上传成功', Get.context!);
      }
    } catch (e) {
      // 使用保存的 dialogContext 关闭对话框
      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop();
      }

      print('上传失败: $e');
      BrnToast.show('上传失败', Get.context!);
    } finally {
      uploadingCerts[certType] = false;
      _emitUpdate(); // 触发 UI 更新
    }
  }

  /// 格式化日期为标准格式 YYYY-MM-DD
  String? _formatDate(dynamic dateStr) {
    if (dateStr == null) return null;

    try {
      final date = DateTime.parse(dateStr.toString());
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return null;
    }
  }

  void _emitUpdate() {
    final validCertificates = certificateData.values.toList();
    widget.onChanged(validCertificates);
  }

  void _handlePreview(String url) {
    if (url.isEmpty) return;

    // 使用对话框预览图片
    showDialog(
      context: Get.context!,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _removeImage(String certType) {
    uploadedImages.remove(certType);
    certificateData.remove(certType);
    _emitUpdate();
    BrnToast.show('已删除', Get.context!);
  }

  /// 暴露给父组件的方法：上传指定类型的证件
  Future<void> uploadCertificate(String certType) async {
    await _handleChooseImage(certType);
  }

  /// 暴露给父组件的方法：直接拍照上传指定类型的证件
  Future<void> uploadCertificateWithCamera(String certType) async {
    await _pickImage(certType, ImageSource.camera);
  }

  /// 暴露给父组件的方法：获取证件类型列表
  List<Map<String, dynamic>> getCertificateTypes() {
    return certificateTypes;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        border: Border.all(color: const Color(0xFFF1F6FF), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: SectionTitle(title: '证件上传', marginBottom: 0),
          ),
          const Divider(height: 1, color: Color(0xFFF1F6FF)),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: Column(
              children: certificateTypes
                  .map(
                    (cert) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingMedium,
                      ),
                      child: _buildCertificateCard(cert),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateCard(Map<String, dynamic> cert) {
    final certType = cert['value'] as String;

    return Obx(() {
      final hasImage =
          uploadedImages.containsKey(certType) &&
          uploadedImages[certType]!.isNotEmpty;
      final isUploading = uploadingCerts[certType] ?? false;

      return SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 证件标题
            Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacingSmall),
              child: Text(
                cert['label'] as String,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF262626),
                ),
              ),
            ),
            // 上传区域 - 使用16:9比例
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = width * 9 / 16; // 16:9比例

                return GestureDetector(
                  onTap: hasImage || isUploading
                      ? null
                      : () => _handleChooseImage(certType),
                  child: Container(
                    width: width,
                    height: height,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: hasImage
                            ? const Color(0xFFE8E8E8)
                            : const Color(0xFFD9D9D9),
                        width: 1,
                        style: hasImage ? BorderStyle.solid : BorderStyle.none,
                      ),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall,
                      ),
                      color: Colors.white,
                    ),
                    child: hasImage
                        ? _buildImagePreview(
                            certType,
                            uploadedImages[certType]!,
                          )
                        : _buildUploadPlaceholder(cert['label'] as String),
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }

  Widget _buildImagePreview(String certType, String imageUrl) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
      child: Stack(
        children: [
          // 图片 - 点击预览
          GestureDetector(
            onTap: () => _handlePreview(imageUrl),
            child: Image.network(
              imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.broken_image,
                  size: 48,
                  color: Color(0xFFD9D9D9),
                ),
              ),
            ),
          ),
          // 删除按钮 - 右上角角标
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => _removeImage(certType),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadPlaceholder(String label) {
    return CustomPaint(
      painter: DashedBorderPainter(
        color: const Color(0xFFD9D9D9),
        strokeWidth: 1,
        dashWidth: 5,
        dashSpace: 3,
        borderRadius: AppConstants.radiusSmall,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
          color: Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add, size: 48, color: Color(0xFFD9D9D9)),
            const SizedBox(height: AppConstants.spacingSmall),
            Text(
              '点击上传${label.replaceAll('(可识别)', '')}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              '支持 jpg、png 格式',
              style: TextStyle(fontSize: 12, color: Color(0xFF999999)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 虚线边框绘制器
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashSpace,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(borderRadius),
        ),
      );

    final dashPath = _createDashedPath(path);
    canvas.drawPath(dashPath, paint);
  }

  Path _createDashedPath(Path source) {
    final Path dest = Path();
    for (final ui.PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double length = draw ? dashWidth : dashSpace;
        if (distance + length > metric.length) {
          if (draw) {
            dest.addPath(
              metric.extractPath(distance, metric.length),
              Offset.zero,
            );
          }
          break;
        }
        if (draw) {
          dest.addPath(
            metric.extractPath(distance, distance + length),
            Offset.zero,
          );
        }
        distance += length;
        draw = !draw;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashSpace != dashSpace ||
        oldDelegate.borderRadius != borderRadius;
  }
}
