import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/auth_repository.dart';

/// 提供 AuthRepository 实例的 Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});
