import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/services/storage_service.dart';

part 'app_provider.g.dart';

/// 应用全局状态（对应原 AppController）
@riverpod
class AppNotifier extends _$AppNotifier {
  late StorageService _storage;

  @override
  FutureOr<AppState> build() async {
    _storage = await StorageService.getInstance();
    return AppState(
      careMode: _storage.getCareMode() ?? false,
      fontSizeLevel: _storage.getFontSizeLevel() ?? 0,
      examGuideVisited: _storage.getExamGuideVisited() ?? false,
    );
  }

  /// 切换关怀模式
  Future<void> toggleCareMode() async {
    final newState = state.value!.copyWith(careMode: !state.value!.careMode);
    state = AsyncData(newState);
    await _storage.setCareMode(newState.careMode);
  }

  /// 设置关怀模式
  Future<void> setCareMode(bool enabled) async {
    final newState = state.value!.copyWith(careMode: enabled);
    state = AsyncData(newState);
    await _storage.setCareMode(enabled);
  }

  /// 设置字体大小级别
  Future<void> setFontSizeLevel(int level) async {
    if (level < 0 || level > 3) return;
    final newState = state.value!.copyWith(fontSizeLevel: level);
    state = AsyncData(newState);
    await _storage.setFontSizeLevel(level);
  }

  /// 获取当前字体缩放倍数
  double get fontSizeScale {
    final s = state.value;
    if (s == null) return 1.0;
    
    if (s.careMode) {
      switch (s.fontSizeLevel) {
        case 0: return 1.2;
        case 1: return 1.3;
        case 2: return 1.4;
        case 3: return 1.5;
        default: return 1.3;
      }
    }
    return 1.0;
  }
}

/// 应用状态模型
class AppState {
  final bool careMode;
  final int fontSizeLevel;
  final bool examGuideVisited;

  AppState({
    required this.careMode,
    required this.fontSizeLevel,
    required this.examGuideVisited,
  });

  AppState copyWith({
    bool? careMode,
    int? fontSizeLevel,
    bool? examGuideVisited,
  }) {
    return AppState(
      careMode: careMode ?? this.careMode,
      fontSizeLevel: fontSizeLevel ?? this.fontSizeLevel,
      examGuideVisited: examGuideVisited ?? this.examGuideVisited,
    );
  }
}
