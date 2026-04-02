import '../errors/failures.dart';

/// 统一的操作结果类型
///
/// 封装成功和失败两种状态，避免使用异常进行流程控制
///
/// 示例：
/// ```dart
/// // Repository 返回 Result
/// Future<Result<User>> login(LoginRequest request) async {
///   try {
///     final user = await _provider.login(request);
///     return Result.success(user);
///   } on DioException catch (e) {
///     return Result.failure(Failure.network(message: e.message ?? '网络错误'));
///   }
/// }
///
/// // Controller 处理 Result
/// final result = await _repository.login(request);
/// result.when(
///   success: (user) => Get.offAllNamed(Routes.home),
///   failure: (failure) => showError(failure.message),
/// );
/// ```
sealed class Result<T> {
  const Result();

  /// 创建成功结果
  const factory Result.success(T data) = Success<T>;

  /// 创建失败结果
  const factory Result.failure(Failure failure) = Failure_<T>;

  /// 是否成功
  bool get isSuccess => this is Success<T>;

  /// 是否失败
  bool get isFailure => this is Failure_<T>;

  /// 获取成功数据（失败时返回 null）
  T? get dataOrNull => switch (this) {
    Success<T>(data: final d) => d,
    Failure_<T>() => null,
  };

  /// 获取失败信息（成功时返回 null）
  Failure? get failureOrNull => switch (this) {
    Success<T>() => null,
    Failure_<T>(failure: final f) => f,
  };

  /// 模式匹配处理结果
  R when<R>({required R Function(T data) success, required R Function(Failure failure) failure}) =>
      switch (this) {
        Success<T>(data: final d) => success(d),
        Failure_<T>(failure: final f) => failure(f),
      };

  /// 可选模式匹配
  R? whenOrNull<R>({R Function(T data)? success, R Function(Failure failure)? failure}) =>
      switch (this) {
        Success<T>(data: final d) => success?.call(d),
        Failure_<T>(failure: final f) => failure?.call(f),
      };

  /// 转换成功数据
  Result<R> map<R>(R Function(T data) transform) => switch (this) {
    Success<T>(data: final d) => Result.success(transform(d)),
    Failure_<T>(failure: final f) => Result.failure(f),
  };

  /// 链式异步操作
  Future<Result<R>> flatMap<R>(Future<Result<R>> Function(T data) transform) async =>
      switch (this) {
        Success<T>(data: final d) => transform(d),
        Failure_<T>(failure: final f) => Result.failure(f),
      };
}

/// 成功结果
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;

  @override
  String toString() => 'Result.success($data)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Success<T> && other.data == data);

  @override
  int get hashCode => data.hashCode;
}

/// 失败结果（内部命名避免与 Failure 类冲突）
final class Failure_<T> extends Result<T> {
  const Failure_(this.failure);

  final Failure failure;

  @override
  String toString() => 'Result.failure($failure)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Failure_<T> && other.failure == failure);

  @override
  int get hashCode => failure.hashCode;
}
