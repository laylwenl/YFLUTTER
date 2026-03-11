/// 进货台账模型
class PurchaseModel {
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

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'supplierName': supplierName,
      'supplierId': supplierId,
      'supplierPhone': supplierPhone,
      'foodName': foodName,
      'foodId': foodId,
      'foodCode': foodCode,
      'purchaseDate': purchaseDate,
      'quantity': quantity,
      'unit': unit,
      'voucherType': voucherType,
      'voucherNumber': voucherNumber,
      'batchNumber': batchNumber,
      'productionDate': productionDate,
      'expiryDate': expiryDate,
      'specification': specification,
      'manufacturer': manufacturer,
      'inspector': inspector,
      'inspectionResult': inspectionReport,
      'storageConditions': storageConditions,
      'remark': remark,
      if (attachments != null)
        'attachments': attachments!.map((e) => e.toJson()).toList(),
    };
  }
}

/// 附件模型
class Attachment {
  final int? fileId;
  final String fileUrl;

  Attachment({
    this.fileId,
    required this.fileUrl,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      fileId: json['fileId'] as int?,
      fileUrl: json['fileUrl'] as String? ?? json['filePath'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (fileId != null) 'fileId': fileId,
      'fileUrl': fileUrl,
    };
  }
}
