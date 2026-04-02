import 'dart:convert';

import 'package:crypto/crypto.dart';

/// 加密工具类
///
/// 注意：需要在 pubspec.yaml 中添加 crypto 依赖
/// ```yaml
/// dependencies:
///   crypto: ^3.0.3
/// ```
abstract class CryptoUtils {
  /// MD5 加密
  static String md5Hash(String input) => md5.convert(utf8.encode(input)).toString();

  /// SHA256 加密
  static String sha256Hash(String input) => sha256.convert(utf8.encode(input)).toString();

  /// SHA1 加密
  static String sha1Hash(String input) => sha1.convert(utf8.encode(input)).toString();

  /// Base64 编码
  static String base64Encode(String input) => base64.encode(utf8.encode(input));

  /// Base64 解码
  static String base64Decode(String input) => utf8.decode(base64.decode(input));

  /// Base64 URL 安全编码
  static String base64UrlEncode(String input) => base64Url.encode(utf8.encode(input));

  /// HMAC-SHA256 签名
  static String hmacSha256(String key, String data) {
    final hmac = Hmac(sha256, utf8.encode(key));
    return hmac.convert(utf8.encode(data)).toString();
  }
}
