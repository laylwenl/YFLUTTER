/// 用户信息模型
class UserModel {
  final int userId;
  final String username;
  final String nickname;
  final String avatar;
  final String? roleCategory; // 角色类别：business/supervision
  final String? roleCode;
  final String? roleName;
  final String? mobile;
  final String? email;
  final int? sex;
  final String? deptName;
  final String? postName;

  UserModel({
    required this.userId,
    required this.username,
    required this.nickname,
    required this.avatar,
    this.roleCategory,
    this.roleCode,
    this.roleName,
    this.mobile,
    this.email,
    this.sex,
    this.deptName,
    this.postName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] as int? ?? json['id'] as int? ?? -1,
      username: json['username'] as String? ?? '',
      nickname:
          json['nickname'] as String? ?? json['realName'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      roleCategory: json['roleCategory'] as String?,
      roleCode: json['roleCode'] as String?,
      roleName: json['roleName'] as String?,
      mobile: json['mobile'] as String? ?? json['phone'] as String?,
      email: json['email'] as String?,
      sex: json['sex'] as int?,
      deptName: json['deptName'] as String?,
      postName: json['postName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'nickname': nickname,
      'avatar': avatar,
      'roleCategory': roleCategory,
      'roleCode': roleCode,
      'roleName': roleName,
      'mobile': mobile,
      'email': email,
      'sex': sex,
      'deptName': deptName,
      'postName': postName,
    };
  }

  UserModel copyWith({
    int? userId,
    String? username,
    String? nickname,
    String? avatar,
    String? roleCategory,
    String? roleCode,
    String? roleName,
    String? mobile,
    String? email,
    int? sex,
    String? deptName,
    String? postName,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      nickname: nickname ?? this.nickname,
      avatar: avatar ?? this.avatar,
      roleCategory: roleCategory ?? this.roleCategory,
      roleCode: roleCode ?? this.roleCode,
      roleName: roleName ?? this.roleName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      sex: sex ?? this.sex,
      deptName: deptName ?? this.deptName,
      postName: postName ?? this.postName,
    );
  }

  bool get isBusiness => roleCategory == 'business';
  bool get isSupervision => roleCategory == 'supervision';
}

/// 企业信息模型
class EnterpriseModel {
  final int? id;
  final String? name;
  final String? creditCode;
  final String? legalPerson;
  final String? address;
  final String? contactPhone;
  final String? enterpriseType; // 企业类型：2-供应商，3-餐饮企业

  EnterpriseModel({
    this.id,
    this.name,
    this.creditCode,
    this.legalPerson,
    this.address,
    this.contactPhone,
    this.enterpriseType,
  });

  factory EnterpriseModel.fromJson(Map<String, dynamic> json) {
    return EnterpriseModel(
      id: json['id'] as int? ?? json['enterpriseId'] as int?,
      name: json['name'] as String?,
      creditCode: json['creditCode'] as String?,
      legalPerson:
          json['legalPerson'] as String? ?? json['legalPersonName'] as String?,
      address: json['address'] as String? ?? json['businessAddress'] as String?,
      contactPhone:
          json['contactPhone'] as String? ?? json['contactNumber'] as String?,
      enterpriseType: json['enterpriseType']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'creditCode': creditCode,
      'legalPerson': legalPerson,
      'address': address,
      'contactPhone': contactPhone,
      'enterpriseType': enterpriseType,
    };
  }
}
