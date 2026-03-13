import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../../../dictionary/index.dart';
import '../../../../data/providers/enterprise_provider.dart';

/// 证书信息模型
class EnterpriseCertificateInfo {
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

  EnterpriseCertificateInfo({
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

  factory EnterpriseCertificateInfo.fromJson(Map<String, dynamic> json) =>
      EnterpriseCertificateInfo(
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

/// 上传项配置
class UploadItem {
  final String type;
  final String label;
  final int index;

  UploadItem({required this.type, required this.label, required this.index});
}

/// OCR 类型常量
class OcrTypeCodes {
  static const String businessLicense = 'business-license';
  static const String foodBusinessLicense = 'food-business-license';
  static const String foodProductionLicense = 'food-production-license';
  static const String foodRegistrationCert = 'food-registration-certificate';
  static const String foodStallCard = 'food-stall-registration-card';
  static const String halalFoodLicense = 'halal-food-license';
}

/// 主体类型常量
class SubjectTypes {
  // 生产企业
  static const String productionEnterprise = '01';
  static const String productionWorkshop = '02';

  // 流通单位
  static const String circulationLarge = '01';
  static const String circulationMedium = '02';
  static const String circulationSmall = '03';
  static const String circulationMicro = '04';
  static const String circulationSmallStore = '05';

  // 餐饮服务
  static const String cateringExtraLarge = '01';
  static const String cateringLarge = '02';
  static const String cateringMedium = '03';
  static const String cateringSmall = '04';
  static const String cateringSmallRestaurant = '05';
  static const String cateringCollege = '06';
  static const String cateringSchool = '07';
  static const String cateringKindergarten = '08';
  static const String cateringHospital = '09';
  static const String cateringNursingHome = '10';
  static const String cateringGovernment = '11';
  static const String cateringCentralKitchen = '12';
  static const String cateringStudentMeal = '13';
  static const String cateringFoodStall = '14';
}

/// 企业证件上传组件
class EnterpriseCertificateUpload extends StatefulWidget {
  final List<EnterpriseCertificateInfo> certificates;
  final Function(List<EnterpriseCertificateInfo>) onChanged;
  final Function(Map<String, dynamic>)? onOcrResult;
  final String enterpriseType;
  final String? subjectType;

  const EnterpriseCertificateUpload({
    super.key,
    required this.certificates,
    required this.onChanged,
    this.onOcrResult,
    required this.enterpriseType,
    this.subjectType,
  });

  @override
  State<EnterpriseCertificateUpload> createState() =>
      EnterpriseCertificateUploadState();
}

class EnterpriseCertificateUploadState
    extends State<EnterpriseCertificateUpload> {
  final ImagePicker _picker = ImagePicker();
  final DictionaryController _dictController = Get.find<DictionaryController>();
  final EnterpriseProvider _enterpriseProvider = EnterpriseProvider();
  final uploadingCerts = <String, bool>{}.obs;
  final uploadedImages = <String, String>{}.obs;
  final certificateData = <String, EnterpriseCertificateInfo>{}.obs;
  List<Map<String, dynamic>> certificateTypes = [];

  @override
  void initState() {
    super.initState();
    _loadCertificateTypes();
    _initCertificates();
  }

  @override
  void didUpdateWidget(EnterpriseCertificateUpload oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.certificates != oldWidget.certificates ||
        widget.enterpriseType != oldWidget.enterpriseType ||
        widget.subjectType != oldWidget.subjectType) {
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
        const allCertTypes = [
          OcrTypeCodes.businessLicense,
          OcrTypeCodes.foodBusinessLicense,
          OcrTypeCodes.foodProductionLicense,
          OcrTypeCodes.foodRegistrationCert,
          OcrTypeCodes.foodStallCard,
          OcrTypeCodes.halalFoodLicense,
        ];
        certificateTypes = options
            .where((opt) => allCertTypes.contains(opt['value']))
            .toList();
      });
    } catch (e) {
      debugPrint('加载证件类型失败: $e');
    }
  }

  /// 获取当前需要显示的上传项
  List<UploadItem> get uploadItems {
    final items = <UploadItem>[];

    // 默认显示营业执照
    final businessLicense = certificateTypes.firstWhereOrNull(
      (cert) => cert['value'] == OcrTypeCodes.businessLicense,
    );
    if (businessLicense != null) {
      items.add(
        UploadItem(
          type: OcrTypeCodes.businessLicense,
          label: businessLicense['label'] as String,
          index: 0,
        ),
      );
    }

    // 根据企业类型和主体类型添加其他证件
    if (widget.subjectType != null && widget.subjectType!.isNotEmpty) {
      final subjectType = _normalizeSubjectType(widget.subjectType!);

      if (widget.enterpriseType == '1') {
        // 生产企业
        if (subjectType == SubjectTypes.productionEnterprise) {
          _addCertType(items, OcrTypeCodes.foodProductionLicense);
        } else if (subjectType == SubjectTypes.productionWorkshop) {
          _addCertType(items, OcrTypeCodes.foodRegistrationCert);
        }
      } else if (widget.enterpriseType == '2') {
        // 流通单位
        if ([
          SubjectTypes.circulationLarge,
          SubjectTypes.circulationMedium,
          SubjectTypes.circulationSmall,
          SubjectTypes.circulationMicro,
        ].contains(subjectType)) {
          _addCertType(items, OcrTypeCodes.foodBusinessLicense);
        } else if (subjectType == SubjectTypes.circulationSmallStore) {
          _addCertType(items, OcrTypeCodes.foodRegistrationCert);
        }
      } else if (widget.enterpriseType == '3') {
        // 餐饮服务
        if (subjectType == SubjectTypes.cateringSmallRestaurant) {
          _addCertType(items, OcrTypeCodes.foodRegistrationCert);
        } else if (subjectType == SubjectTypes.cateringFoodStall) {
          _addCertType(items, OcrTypeCodes.foodStallCard);
        } else {
          _addCertType(items, OcrTypeCodes.foodBusinessLicense);
        }
      }
    }

    // 添加已上传但不在标准配置中的证书
    for (var cert in widget.certificates) {
      if (!items.any((item) => item.type == cert.certificateType)) {
        final certInfo = certificateTypes.firstWhereOrNull(
          (c) => c['value'] == cert.certificateType,
        );
        if (certInfo != null) {
          items.add(
            UploadItem(
              type: cert.certificateType,
              label: certInfo['label'] as String,
              index: items.length,
            ),
          );
        }
      }
    }

    return items.asMap().entries.map((e) {
      return UploadItem(type: e.value.type, label: e.value.label, index: e.key);
    }).toList();
  }

  void _addCertType(List<UploadItem> items, String certType) {
    if (items.any((item) => item.type == certType)) return;

    final certInfo = certificateTypes.firstWhereOrNull(
      (cert) => cert['value'] == certType,
    );
    if (certInfo != null) {
      items.add(
        UploadItem(
          type: certType,
          label: certInfo['label'] as String,
          index: items.length,
        ),
      );
    }
  }

  String _normalizeSubjectType(String value) {
    final trimmed = value.replaceAll(RegExp(r'^0+'), '');
    return trimmed.isEmpty
        ? '0'
        : (trimmed.length == 1 ? '0$trimmed' : trimmed);
  }

  Future<void> _handleChooseImage(String certType) async {
    _showImageSourceDialog(certType);
  }

  void _showImageSourceDialog(String certType) {
    List<BrnCommonActionSheetItem> actions = [
      BrnCommonActionSheetItem(
        '从相册选择',
        actionStyle: BrnCommonActionSheetItemStyle.normal,
      ),
      BrnCommonActionSheetItem(
        '拍照',
        actionStyle: BrnCommonActionSheetItemStyle.normal,
      ),
    ];

    if (!mounted || !context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) {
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
    print('_pickImage 开始: certType=$certType, source=$source');
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      print('图片选择结果: ${image?.path}');

      if (image != null) {
        await _handleUpload(image.path, certType);
      } else {
        print('用户取消了图片选择');
      }
    } catch (e) {
      print('选择图片失败: $e');
      // 使用 mounted 检查，避免在组件销毁后显示 Toast
      if (mounted && context.mounted) {
        BrnToast.show('选择图片失败', context);
      }
    }
  }

  Future<void> _handleUpload(String filePath, String certType) async {
    uploadingCerts[certType] = true;
    _emitUpdate();

    BuildContext? dialogContext;

    if (!mounted || !context.mounted) {
      uploadingCerts[certType] = false;
      _emitUpdate();
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        dialogContext = ctx;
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
      final result = await _enterpriseProvider.uploadBusinessLicenseOCR(
        filePath,
        certType,
      );

      final fileInfo = result['fileInfo'] as Map<String, dynamic>?;
      final ocrResult = result['ocrResult'] as Map<String, dynamic>?;

      final imageUrl = fileInfo?['previewUrl'] ?? fileInfo?['fileUrl'] ?? '';

      if (imageUrl.isEmpty) {
        throw Exception('未获取到图片URL');
      }

      final certificateInfo = EnterpriseCertificateInfo(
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

      _emitUpdate();

      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop();
      }

      if (ocrResult != null && widget.onOcrResult != null) {
        final ocrData = {
          'companyName': ocrResult['companyName'] ?? '',
          'creditCode': ocrResult['creditCode'] ?? '',
          'legalPerson': ocrResult['legalPerson'] ?? '',
          'registeredCapital': ocrResult['registeredCapital'] ?? '',
          'registrationDate': ocrResult['registrationDate'] ?? '',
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
        if (mounted && context.mounted) {
          BrnToast.show('证书识别成功', context);
        }
      } else {
        if (mounted && context.mounted) {
          BrnToast.show('上传成功', context);
        }
      }
    } catch (e) {
      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop();
      }
      if (mounted && context.mounted) {
        BrnToast.show('上传失败', context);
      }
    } finally {
      uploadingCerts[certType] = false;
      _emitUpdate();
    }
  }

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

    if (!mounted || !context.mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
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
    if (mounted && context.mounted) {
      BrnToast.show('已删除', context);
    }
  }

  /// 暴露给父组件的方法：直接拍照上传指定类型的证件
  Future<void> uploadCertificateWithCamera(String certType) async {
    await _pickImage(certType, ImageSource.camera);
  }

  /// 暴露给父组件的方法：从相册选择上传指定类型的证件
  Future<void> uploadCertificateFromGallery(String certType) async {
    await _pickImage(certType, ImageSource.gallery);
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
              children: uploadItems
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingMedium,
                      ),
                      child: _buildCertificateCard(item),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateCard(UploadItem item) {
    final certType = item.type;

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
            Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacingSmall),
              child: Text(
                item.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF262626),
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = width * 9 / 16;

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
                        : _buildUploadPlaceholder(item.label),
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
                      color: Colors.black.withValues(alpha: 0.2),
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
