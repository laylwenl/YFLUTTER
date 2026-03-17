/// 食品模型
class FoodModel {
  final int? id;
  final String foodName;
  final String? foodCode;
  final String? category;
  final String? brand;
  final String? specifications;
  final String? unit;
  final String? productionLicense;
  final String? manufacturer;
  final String? shelfLife;
  final String? storageConditions;
  final String? remark;
  final String? createTime;
  final String? updateTime;
  // 食品档案相关字段
  final String? batchNumber;
  final String? createdAt;
  final String? expiresAt;
  final String? origin;
  final int? enterpriseId;
  final int? supplierId;
  final String? supplierName;
  final int? stockQuantity;
  final String? stockStatus;
  final String? ingredients;
  final String? standardCode;
  final String? licenseNumber;
  final String? inspectionReportNo;
  final String? inspectionReportUrl;
  final bool? isHalal;
  final String? source;
  final List<FoodAttachmentItem>? attachments;
  final List<EnterpriseItem>? enterprises;
  final List<EnterpriseItem>? enterpriseList;
  final List<EnterpriseItem>? supplierList;
  final bool? canOperate;

  FoodModel({
    this.id,
    required this.foodName,
    this.foodCode,
    this.category,
    this.brand,
    this.specifications,
    this.unit,
    this.productionLicense,
    this.manufacturer,
    this.shelfLife,
    this.storageConditions,
    this.remark,
    this.createTime,
    this.updateTime,
    this.batchNumber,
    this.createdAt,
    this.expiresAt,
    this.origin,
    this.enterpriseId,
    this.supplierId,
    this.supplierName,
    this.stockQuantity,
    this.stockStatus,
    this.ingredients,
    this.standardCode,
    this.licenseNumber,
    this.inspectionReportNo,
    this.inspectionReportUrl,
    this.isHalal,
    this.source,
    this.attachments,
    this.enterprises,
    this.enterpriseList,
    this.supplierList,
    this.canOperate,
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'] as int?,
      foodName: json['foodName'] as String? ?? '',
      foodCode: json['foodCode'] as String?,
      category: json['category'] as String?,
      brand: json['brand'] as String?,
      specifications: json['specifications'] as String?,
      unit: json['unit'] as String?,
      productionLicense: json['productionLicense'] as String?,
      manufacturer: json['manufacturer'] as String?,
      shelfLife: json['shelfLife'] as String?,
      storageConditions: json['storageConditions'] as String?,
      remark: json['remark'] as String?,
      createTime: json['createTime'] as String?,
      updateTime: json['updateTime'] as String?,
      batchNumber: json['batchNumber'] as String?,
      createdAt: json['createdAt'] as String?,
      expiresAt: json['expiresAt'] as String?,
      origin: json['origin'] as String?,
      enterpriseId: json['enterpriseId'] as int?,
      supplierId: json['supplierId'] as int?,
      supplierName: json['supplierName'] as String?,
      stockQuantity: json['stockQuantity'] as int?,
      stockStatus: json['stockStatus'] as String?,
      ingredients: json['ingredients'] as String?,
      standardCode: json['standardCode'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      inspectionReportNo: json['inspectionReportNo'] as String?,
      inspectionReportUrl: json['inspectionReportUrl'] as String?,
      isHalal: json['isHalal'] as bool?,
      source: json['source'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => FoodAttachmentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      enterprises: _parseEnterprises(json['enterprises']),
      enterpriseList: _parseEnterprises(json['enterpriseList']),
      supplierList: _parseEnterprises(json['supplierList']),
      canOperate: json['canOperate'] as bool?,
    );
  }

  static List<EnterpriseItem>? _parseEnterprises(dynamic data) {
    if (data == null) return null;
    if (data is List<dynamic>) {
      return data
          .map((e) {
            if (e is Map<String, dynamic>) {
              return EnterpriseItem.fromJson(e);
            } else if (e is int) {
              return EnterpriseItem(id: e);
            }
            return null;
          })
          .whereType<EnterpriseItem>()
          .toList();
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'foodName': foodName,
      'foodCode': foodCode,
      'category': category,
      'brand': brand,
      'specifications': specifications,
      'unit': unit,
      'productionLicense': productionLicense,
      'manufacturer': manufacturer,
      'shelfLife': shelfLife,
      'storageConditions': storageConditions,
      'remark': remark,
      'batchNumber': batchNumber,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
      'origin': origin,
      'enterpriseId': enterpriseId,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'stockQuantity': stockQuantity,
      'stockStatus': stockStatus,
      'ingredients': ingredients,
      'standardCode': standardCode,
      'licenseNumber': licenseNumber,
      'inspectionReportNo': inspectionReportNo,
      'inspectionReportUrl': inspectionReportUrl,
      'isHalal': isHalal,
      'source': source,
      if (attachments != null)
        'attachments': attachments!.map((a) => a.toJson()).toList(),
      if (enterprises != null)
        'enterprises': enterprises!.map((e) => e.id).toList(),
    };
  }
}

/// 食品附件项
class FoodAttachmentItem {
  final int? id;
  final int? foodId;
  final int? fileId;
  final String fileUrl;
  final int? trashed;

  FoodAttachmentItem({
    this.id,
    this.foodId,
    this.fileId,
    required this.fileUrl,
    this.trashed,
  });

  factory FoodAttachmentItem.fromJson(Map<String, dynamic> json) {
    return FoodAttachmentItem(
      id: json['id'] as int?,
      foodId: json['foodId'] as int?,
      fileId: json['fileId'] as int?,
      fileUrl: json['fileUrl'] as String? ?? '',
      trashed: json['trashed'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (foodId != null) 'foodId': foodId,
      if (fileId != null) 'fileId': fileId,
      'fileUrl': fileUrl,
      if (trashed != null) 'trashed': trashed,
    };
  }
}

/// 企业项
class EnterpriseItem {
  final int? id;
  final String? name;

  EnterpriseItem({this.id, this.name});

  factory EnterpriseItem.fromJson(Map<String, dynamic> json) {
    return EnterpriseItem(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {if (id != null) 'id': id, if (name != null) 'name': name};
  }
}
