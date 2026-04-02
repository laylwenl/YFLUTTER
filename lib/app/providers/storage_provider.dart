import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/storage_service.dart';

/// 提供 StorageService 实例的 Provider
/// 已经在 main.dart 中通过 StorageService.getInstance() 初始化
final storageProvider = Provider<StorageService>((ref) {
  // 由于已经在 main.dart 中异步初始化并确保了单例逻辑
  // 这里可以直接返回，但为了严谨，我们通常会在 main 中用 ProviderScope 的 values 覆盖它
  // 或者在这里抛出错误提示必须先初始化
  throw UnimplementedError('storageProvider must be initialized in main');
});
