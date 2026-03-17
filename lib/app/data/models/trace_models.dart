/// 追溯查询相关数据模型
class EnterpriseItem {
  final int id;
  final String name;
  final String? legalPersonName;
  final String? contactNumber;
  final String? businessAddress;

  EnterpriseItem({
    required this.id,
    required this.name,
    this.legalPersonName,
    this.contactNumber,
    this.businessAddress,
  });

  factory EnterpriseItem.fromJson(Map<String, dynamic> json) {
    return EnterpriseItem(
      id: json['id'] as int,
      name: json['name'] as String,
      legalPersonName: json['legalPersonName'] as String?,
      contactNumber: json['contactNumber'] as String?,
      businessAddress: json['businessAddress'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'legalPersonName': legalPersonName,
      'contactNumber': contactNumber,
      'businessAddress': businessAddress,
    };
  }
}

class EnterpriseListResponse {
  final int total;
  final List<EnterpriseItem> list;
  final int pageNum;
  final int pageSize;

  EnterpriseListResponse({
    required this.total,
    required this.list,
    required this.pageNum,
    required this.pageSize,
  });

  factory EnterpriseListResponse.fromJson(Map<String, dynamic> json) {
    return EnterpriseListResponse(
      total: json['total'] as int,
      list: (json['list'] as List<dynamic>)
          .map((e) => EnterpriseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pageNum: json['pageNum'] as int,
      pageSize: json['pageSize'] as int,
    );
  }
}

class EnterpriseDetail {
  final int id;
  final String creditCode;
  final String name;
  final String? legalPersonName;
  final String? contactNumber;
  final String? enterpriseCategory;
  final String? establishedAt;
  final String? businessAddress;
  final String? registrationAuthority;
  final String? registerStatus;
  final dynamic registeredCapital;
  final String? subjectType;
  final String? riskLevel;
  final String? enterpriseStatus;
  final dynamic isHalal;
  final String? businessScope;
  final String? licenseNumber;
  final String? licenseExpireDate;
  final String? businessItems;
  final String? foodCategory;
  final String? businessFormat;
  final String? enterpriseType;

  EnterpriseDetail({
    required this.id,
    required this.creditCode,
    required this.name,
    this.legalPersonName,
    this.contactNumber,
    this.enterpriseCategory,
    this.establishedAt,
    this.businessAddress,
    this.registrationAuthority,
    this.registerStatus,
    this.registeredCapital,
    this.subjectType,
    this.riskLevel,
    this.enterpriseStatus,
    this.isHalal,
    this.businessScope,
    this.licenseNumber,
    this.licenseExpireDate,
    this.businessItems,
    this.foodCategory,
    this.businessFormat,
    this.enterpriseType,
  });

  factory EnterpriseDetail.fromJson(Map<String, dynamic> json) {
    return EnterpriseDetail(
      id: json['id'] as int,
      creditCode: json['creditCode'] as String,
      name: json['name'] as String,
      legalPersonName: json['legalPersonName'] as String?,
      contactNumber: json['contactNumber'] as String?,
      enterpriseCategory: json['enterpriseCategory'] as String?,
      establishedAt: json['establishedAt'] as String?,
      businessAddress: json['businessAddress'] as String?,
      registrationAuthority: json['registrationAuthority'] as String?,
      registerStatus: json['registerStatus'] as String?,
      registeredCapital: json['registeredCapital'],
      subjectType: json['subjectType'] as String?,
      riskLevel: json['riskLevel'] as String?,
      enterpriseStatus: json['enterpriseStatus'] as String?,
      isHalal: json['isHalal'],
      businessScope: json['businessScope'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      licenseExpireDate: json['licenseExpireDate'] as String?,
      businessItems: json['businessItems'] as String?,
      foodCategory: json['foodCategory'] as String?,
      businessFormat: json['businessFormat'] as String?,
      enterpriseType: json['enterpriseType'] as String?,
    );
  }
}

class SupplierItem {
  final int id;
  final String name;
  final String? creditCode;
  final String? legalPersonName;
  final String? contactNumber;
  final String? businessAddress;
  final String? enterpriseStatus;
  final String? establishedAt;

  SupplierItem({
    required this.id,
    required this.name,
    this.creditCode,
    this.legalPersonName,
    this.contactNumber,
    this.businessAddress,
    this.enterpriseStatus,
    this.establishedAt,
  });

  factory SupplierItem.fromJson(Map<String, dynamic> json) {
    return SupplierItem(
      id: json['id'] as int,
      name: json['name'] as String,
      creditCode: json['creditCode'] as String?,
      legalPersonName: json['legalPersonName'] as String?,
      contactNumber: json['contactNumber'] as String?,
      businessAddress: json['businessAddress'] as String?,
      enterpriseStatus: json['enterpriseStatus'] as String?,
      establishedAt: json['establishedAt'] as String?,
    );
  }
}

class SupplierListResponse {
  final List<SupplierItem> list;

  SupplierListResponse({required this.list});

  factory SupplierListResponse.fromJson(Map<String, dynamic> json) {
    // 兼容两种返回格式：直接数组或包含list字段的对象
    if (json.containsKey('list')) {
      return SupplierListResponse(
        list: (json['list'] as List<dynamic>)
            .map((e) => SupplierItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } else {
      // 如果是直接返回数组，需要在外层处理
      return SupplierListResponse(list: []);
    }
  }
}

class FoodItem {
  final int id;
  final String foodName;
  final String? foodCode;
  final String? specifications;
  final String? category;
  final String? manufacturer;
  final String? origin;
  final String? batchNumber;
  final String? createdAt;
  final String? expiresAt;
  final double? stockQuantity;
  final String? standardCode;
  final String? licenseNumber;
  final String? inspectionReportNo;
  final String? source;
  final String? createEnterpriseName;

  FoodItem({
    required this.id,
    required this.foodName,
    this.foodCode,
    this.specifications,
    this.category,
    this.manufacturer,
    this.origin,
    this.batchNumber,
    this.createdAt,
    this.expiresAt,
    this.stockQuantity,
    this.standardCode,
    this.licenseNumber,
    this.inspectionReportNo,
    this.source,
    this.createEnterpriseName,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as int,
      foodName: json['foodName'] as String,
      foodCode: json['foodCode'] as String?,
      specifications: json['specifications'] as String?,
      category: json['category'] as String?,
      manufacturer: json['manufacturer'] as String?,
      origin: json['origin'] as String?,
      batchNumber: json['batchNumber'] as String?,
      createdAt: json['createdAt'] as String?,
      expiresAt: json['expiresAt'] as String?,
      stockQuantity: (json['stockQuantity'] as num?)?.toDouble(),
      standardCode: json['standardCode'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      inspectionReportNo: json['inspectionReportNo'] as String?,
      source: json['source'] as String?,
      createEnterpriseName: json['createEnterpriseName'] as String?,
    );
  }
}

class FoodListResponse {
  final int total;
  final List<FoodItem> list;
  final int pageNum;
  final int pageSize;
  final bool hasNextPage;

  FoodListResponse({
    required this.total,
    required this.list,
    required this.pageNum,
    required this.pageSize,
    required this.hasNextPage,
  });

  factory FoodListResponse.fromJson(Map<String, dynamic> json) {
    return FoodListResponse(
      total: json['total'] as int,
      list: (json['list'] as List<dynamic>)
          .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pageNum: json['pageNum'] as int,
      pageSize: json['pageSize'] as int,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
    );
  }
}

/// 追溯时间轴节点
class TraceNode {
  final String purchaseDate;
  final double purchaseQuantity;
  final String? purchaseAmount;
  final String purchaser;
  final String? voucherType;
  final String? inspector;
  final int? inspectionResult;
  final int enterpriseId;
  final String enterpriseName;
  final int supplierId;
  final String supplierName;

  TraceNode({
    required this.purchaseDate,
    required this.purchaseQuantity,
    this.purchaseAmount,
    required this.purchaser,
    this.voucherType,
    this.inspector,
    this.inspectionResult,
    required this.enterpriseId,
    required this.enterpriseName,
    required this.supplierId,
    required this.supplierName,
  });

  factory TraceNode.fromJson(Map<String, dynamic> json) {
    return TraceNode(
      purchaseDate: json['purchaseDate'] as String,
      purchaseQuantity: (json['purchaseQuantity'] as num).toDouble(),
      purchaseAmount: json['purchaseAmount'] as String?,
      purchaser: json['purchaser'] as String,
      voucherType: json['voucherType'] as String?,
      inspector: json['inspector'] as String?,
      inspectionResult: json['inspectionResult'] as int?,
      enterpriseId: json['enterpriseId'] as int,
      enterpriseName: json['enterpriseName'] as String,
      supplierId: json['supplierId'] as int,
      supplierName: json['supplierName'] as String,
    );
  }
}

/// 追溯时间轴详情
class FoodTraceTimeline {
  final FoodItem foodInfo;
  final List<TraceNode> nodes;

  FoodTraceTimeline({required this.foodInfo, required this.nodes});

  factory FoodTraceTimeline.fromJson(Map<String, dynamic> json) {
    return FoodTraceTimeline(
      foodInfo: FoodItem.fromJson(json['foodInfo'] as Map<String, dynamic>),
      nodes: (json['nodes'] as List<dynamic>)
          .map((e) => TraceNode.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
