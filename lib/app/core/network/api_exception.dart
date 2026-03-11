/// API 异常类
class ApiException implements Exception {
  final int code;
  final String message;

  ApiException({
    required this.code,
    required this.message,
  });

  @override
  String toString() {
    return 'ApiException(code: $code, message: $message)';
  }
}
