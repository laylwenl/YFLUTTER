import 'package:mockito/annotations.dart';
import 'package:y_flutter/app/core/services/storage_service.dart';
import 'package:y_flutter/app/data/repositories/auth_repository.dart';

@GenerateNiceMocks([
  MockSpec<StorageService>(),
  MockSpec<AuthRepository>(),
])
void main() {}
