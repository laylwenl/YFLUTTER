/// 登录表单
class LoginForm {

  LoginForm({
    required this.username,
    required this.password,
    this.captcha = true,
  });
  final String username;
  final String password;
  final bool captcha;

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'captcha': captcha,
    };
  }
}

/// Token信息（单Token模式）
class TokenInfo {

  TokenInfo({
    required this.token,
    required this.expiresIn,
    this.refreshToken,
  });

  factory TokenInfo.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final expireTime = json['expireTime'] as int;
    final expiresIn = ((expireTime - now) / 1000).floor().clamp(0, double.infinity).toInt();

    return TokenInfo(
      token: json['token'] as String,
      expiresIn: expiresIn,
      refreshToken: json['refreshToken'] as String?,
    );
  }
  final String token;
  final int expiresIn;
  final String? refreshToken;

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'expiresIn': expiresIn,
      if (refreshToken != null) 'refreshToken': refreshToken,
    };
  }
}

/// 双Token信息
class DoubleTokenInfo {

  DoubleTokenInfo({
    required this.accessToken,
    required this.accessExpiresIn,
    required this.refreshToken,
    required this.refreshExpiresIn,
  });

  factory DoubleTokenInfo.fromJson(Map<String, dynamic> json) {
    return DoubleTokenInfo(
      accessToken: json['accessToken'] as String,
      accessExpiresIn: json['accessExpiresIn'] as int,
      refreshToken: json['refreshToken'] as String,
      refreshExpiresIn: json['refreshExpiresIn'] as int,
    );
  }
  final String accessToken;
  final int accessExpiresIn;
  final String refreshToken;
  final int refreshExpiresIn;

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'accessExpiresIn': accessExpiresIn,
      'refreshToken': refreshToken,
      'refreshExpiresIn': refreshExpiresIn,
    };
  }
}
