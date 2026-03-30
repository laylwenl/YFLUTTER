/// 供应商/企业模型
class SupplierModel {

  SupplierModel({
    required this.name, this.id,
    this.creditCode,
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
    this.relationId,
    this.certificates,
    this.createTime,
    this.updateTime,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'] as int?,
      creditCode: json['creditCode'] as String?,
      name: json['name'] as String? ?? '',
      legalPersonName: json['legalPersonName'] as String?,
      contactNumber: json['contactNumber'] as String?,
      enterpriseCategory: json['enterpriseCategory'] as String?,
      establishedAt: json['establishedAt'] as String?,
      businessAddress: json['businessAddress'] as String?,
      registrationAuthority: json['registrationAuthority'] as String?,
      registerStatus: json['registerStatus'] as String?,
      registeredCapital: json['registeredCapital'] as String?,
      subjectType: json['subjectType'] as String?,
      riskLevel: json['riskLevel'] as String?,
      enterpriseStatus: json['enterpriseStatus'] as String?,
      isHalal: json['isHalal'] as int?,
      businessScope: json['businessScope'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      licenseExpireDate: json['licenseExpireDate'] as String?,
      businessItems: json['businessItems'] as String?,
      foodCategory: json['foodCategory'] as String?,
      businessFormat: json['businessFormat'] as String?,
      enterpriseType: json['enterpriseType'], // 可以是字符串或数字
      relationId: json['relationId'] as int?,
      certificates: json['certificates'],
      createTime: json['createTime'] as String?,
      updateTime: json['updateTime'] as String?,
    );
  }
  final int? id;
  final String? creditCode;
  final String name;
  final String? legalPersonName;
  final String? contactNumber;
  final String? enterpriseCategory;
  final String? establishedAt;
  final String? businessAddress;
  final String? registrationAuthority;
  final String? registerStatus;
  final String? registeredCapital;
  final String? subjectType;
  final String? riskLevel;
  final String? enterpriseStatus;
  final int? isHalal;
  final String? businessScope;
  final String? licenseNumber;
  final String? licenseExpireDate;
  final String? businessItems;
  final String? foodCategory;
  final String? businessFormat;
  final dynamic enterpriseType; // 企业类型：可以是字符串或数字 "2"/2-供应商，"3"/3-餐饮企业
  final int? relationId;
  final dynamic certificates;
  final String? createTime;
  final String? updateTime;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{'name': name};

    // 只添加非 null 的字段
    if (id != null) json['id'] = id;
    if (creditCode != null) json['creditCode'] = creditCode;
    if (legalPersonName != null) json['legalPersonName'] = legalPersonName;
    if (contactNumber != null) json['contactNumber'] = contactNumber;
    if (establishedAt != null) json['establishedAt'] = establishedAt;
    if (businessAddress != null) json['businessAddress'] = businessAddress;
    if (enterpriseType != null) json['enterpriseType'] = enterpriseType;
    if (certificates != null) json['certificates'] = certificates;

    // 以下字段仅在非 null 时添加
    if (enterpriseCategory != null) {
      json['enterpriseCategory'] = enterpriseCategory;
    }
    if (registrationAuthority != null) {
      json['registrationAuthority'] = registrationAuthority;
    }
    if (registerStatus != null) json['registerStatus'] = registerStatus;
    if (registeredCapital != null) {
      json['registeredCapital'] = registeredCapital;
    }
    if (subjectType != null) json['subjectType'] = subjectType;
    if (riskLevel != null) json['riskLevel'] = riskLevel;
    if (enterpriseStatus != null) json['enterpriseStatus'] = enterpriseStatus;
    if (isHalal != null) json['isHalal'] = isHalal;
    if (businessScope != null) json['businessScope'] = businessScope;
    if (licenseNumber != null) json['licenseNumber'] = licenseNumber;
    if (licenseExpireDate != null) {
      json['licenseExpireDate'] = licenseExpireDate;
    }
    if (businessItems != null) json['businessItems'] = businessItems;
    if (foodCategory != null) json['foodCategory'] = foodCategory;
    if (businessFormat != null) json['businessFormat'] = businessFormat;
    if (relationId != null) json['relationId'] = relationId;

    return json;
  }
}
