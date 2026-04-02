import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// 用户模型
@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    /// 用户 ID
    required String id,

    /// 用户名
    required String username,

    /// 昵称
    String? nickname,

    /// 头像 URL
    String? avatar,

    /// 手机号
    String? phone,

    /// 邮箱
    String? email,

    /// 角色
    @Default([]) List<String> roles,

    /// 创建时间
    String? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}
