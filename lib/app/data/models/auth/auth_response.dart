import 'package:freezed_annotation/freezed_annotation.dart';

import '../user/user_model.dart';

part 'auth_response.freezed.dart';
part 'auth_response.g.dart';

/// 认证响应模型
@freezed
class AuthResponse with _$AuthResponse {
  const factory AuthResponse({
    /// 访问令牌
    required String accessToken,

    /// 刷新令牌
    String? refreshToken,

    /// 令牌过期时间（时间戳，毫秒）
    int? expiresAt,

    /// 用户信息
    UserModel? user,
  }) = _AuthResponse;

  factory AuthResponse.fromJson(Map<String, dynamic> json) => _$AuthResponseFromJson(json);
}
