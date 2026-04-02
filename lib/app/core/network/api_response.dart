/// 统一 API 响应格式
///
/// 对应后端返回的标准 JSON 结构：
/// ```json
/// {
///   "code": 200,
///   "message": "success",
///   "data": { ... }
/// }
/// ```
class ApiResponse<T> {
  const ApiResponse({required this.code, required this.message, this.data});

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(dynamic)? fromJsonT) {
    return ApiResponse<T>(
      code: json['code'] as int? ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
    );
  }

  final int code;
  final String message;
  final T? data;

  bool get isSuccess => code == 200;

  @override
  String toString() => 'ApiResponse(code: $code, message: $message, data: $data)';
}
