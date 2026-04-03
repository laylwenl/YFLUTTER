import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Riverpod 状态变更日志记录器
class RiverpodLogger extends ProviderObserver {
  RiverpodLogger(this._talker);

  final Talker _talker;

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    _talker.verbose(
      '[Riverpod] Update: ${provider.name ?? provider.runtimeType}\n'
      '  - Previous: $previousValue\n'
      '  - New: $newValue',
    );
  }

  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) {
    _talker.verbose('[Riverpod] Add: ${provider.name ?? provider.runtimeType} -> $value');
  }

  @override
  void didDisposeProvider(
    ProviderBase<Object?> provider,
    ProviderContainer container,
  ) {
    _talker.verbose('[Riverpod] Dispose: ${provider.name ?? provider.runtimeType}');
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    _talker.handle(error, stackTrace, '[Riverpod] Fail: ${provider.name ?? provider.runtimeType}');
  }
}
