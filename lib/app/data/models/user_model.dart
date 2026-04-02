/// 用户信息模型
class UserModel {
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
      nickname: json['nickname'] as String? ?? json['realName'] as String? ?? '',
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
  final int userId;
  final String username;
  final String nickname;
  final String avatar;
  final String? roleCategory;
  final String? roleCode;
  final String? roleName;
  final String? mobile;
  final String? email;
  final int? sex;
  final String? deptName;
  final String? postName;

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
}
