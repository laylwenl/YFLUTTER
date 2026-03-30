/// 进货台账模型
class PurchaseModel {

  PurchaseModel({
    this.id,
    this.supplierName,
    this.supplierId,
    this.supplierPhone,
    this.foodName,
    this.foodId,
    this.foodCode,
    this.purchaseDate,
    this.quantity,
    this.unit,
    this.voucherType,
    this.voucherNumber,
    this.batchNumber,
    this.productionDate,
    this.expiryDate,
    this.specification,
    this.manufacturer,
    this.inspector,
    this.inspectionReport,
    this.storageConditions,
    this.remark,
    this.createTime,
    this.updateTime,
    this.attachments,
  });

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    return PurchaseModel(
      id: json['id'] as int?,
      supplierName: json['supplierName'] as String?,
      supplierId: json['supplierId'] as int?,
      supplierPhone: json['supplierPhone'] as String?,
      foodName: json['foodName'] as String?,
      foodId: json['foodId'] as int?,
      foodCode: json['foodCode'] as String?,
      purchaseDate: json['purchaseDate'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble(),
      unit: json['unit'] as String?,
      voucherType: json['voucherType'] as String?,
      voucherNumber: json['voucherNumber'] as String?,
      batchNumber: json['batchNumber'] as String?,
      productionDate: json['productionDate'] as String?,
      expiryDate: json['expiryDate'] as String?,
      specification: json['specification'] as String?,
      manufacturer: json['manufacturer'] as String?,
      inspector: json['inspector'] as String?,
      inspectionReport: json['inspectionResult']?.toString(),
      storageConditions: json['storageConditions'] as String?,
      remark: json['remark'] as String?,
      createTime: json['createTime'] as String?,
      updateTime: json['updateTime'] as String?,
      attachments: json['attachments'] != null
          ? (json['attachments'] as List)
                .map((e) => Attachment.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
    );
  }
  final int? id;
  final String? supplierName;
  final int? supplierId;
  final String? supplierPhone;
  final String? foodName;
  final int? foodId;
  final String? foodCode;
  final String? purchaseDate;
  final double? quantity;
  final String? unit;
  final String? voucherType;
  final String? voucherNumber;
  final String? batchNumber;
  final String? productionDate;
  final String? expiryDate;
  final String? specification;
  final String? manufacturer;
  final String? inspector;
  final String? inspectionReport;
  final String? storageConditions;
  final String? remark;
  final String? createTime;
  final String? updateTime;
  final List<Attachment>? attachments;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    json['id'] = id;
    json['supplierName'] = supplierName;
    json['supplierId'] = supplierId;
    json['supplierPhone'] = supplierPhone;
    json['foodName'] = foodName;
    json['foodId'] = foodId;
    json['foodCode'] = foodCode;
    json['purchaseDate'] = purchaseDate;
    json['quantity'] = quantity;
    json['unit'] = unit;
    json['voucherType'] = voucherType;
    json['voucherNumber'] = voucherNumber;
    json['batchNumber'] = batchNumber;
    json['productionDate'] = productionDate;
    json['expiryDate'] = expiryDate;
    json['specification'] = specification;
    json['manufacturer'] = manufacturer;
    json['inspector'] = inspector;
    json['inspectionResult'] = inspectionReport;
    json['storageConditions'] = storageConditions;
    json['remark'] = remark;
    if (attachments != null) {
      json['attachments'] = attachments!.map((e) => e.toJson()).toList();
    }

    return json;
  }
}

/// 附件模型
class Attachment {

  Attachment({required this.fileUrl, this.fileId});

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      fileId: json['fileId'] as int?,
      fileUrl: json['filePath'] as String? ?? json['fileUrl'] as String? ?? '',
    );
  }
  final int? fileId;
  final String fileUrl;

  Map<String, dynamic> toJson() {
    return {if (fileId != null) 'fileId': fileId, 'filePath': fileUrl};
  }
}
