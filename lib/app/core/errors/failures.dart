import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// 统一的失败类型定义
///
/// 使用 freezed 生成联合类型，覆盖所有可能的失败场景
///
/// 示例：
/// ```dart
/// void handleFailure(Failure failure) {
///   failure.when(
///     network: (message, _) => showToast(message),
///     server: (message, code) => showToast('[$code] $message'),
///     unauthorized: (_) => Get.offAllNamed(Routes.login),
///     parse: (message) => logger.error(message),
///     unknown: (message) => showToast(message),
///   );
/// }
/// ```
@freezed
class Failure with _$Failure {
  /// 网络连接失败（超时、无网络等）
  const factory Failure.network({required String message, int? statusCode}) = NetworkFailure;

  /// 服务器返回错误（4xx、5xx）
  const factory Failure.server({required String message, required int code}) = ServerFailure;

  /// 数据解析失败
  const factory Failure.parse({required String message}) = ParseFailure;

  /// 未授权（401，Token 过期等）
  const factory Failure.unauthorized({required String message}) = UnauthorizedFailure;

  /// 未知错误
  const factory Failure.unknown({required String message}) = UnknownFailure;
}
