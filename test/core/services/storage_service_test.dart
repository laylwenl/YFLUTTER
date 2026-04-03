import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:y_flutter/app/core/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StorageService Test', () {
    late StorageService storageService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      storageService = StorageService(prefs);
    });

    test('setString and getString', () async {
      await storageService.setString('test_key', 'test_value');
      final value = storageService.getString('test_key');
      expect(value, 'test_value');
    });

    test('setAccessToken and getAccessToken', () async {
      await storageService.setAccessToken('my_token');
      expect(storageService.getAccessToken(), 'my_token');
    });

    test('auth data formatting and clear', () async {
      await storageService.setAccessToken('test_token');
      await storageService.setRefreshToken('test_refresh');
      await storageService.setUserInfo({'name': 'admin'});

      expect(storageService.getAccessToken(), 'test_token');
      expect(storageService.getRefreshToken(), 'test_refresh');
      expect(storageService.getUserInfo()?['name'], 'admin');

      await storageService.clearAuthData();

      expect(storageService.getAccessToken(), null);
      expect(storageService.getRefreshToken(), null);
      expect(storageService.getUserInfo(), null);
    });
  });
}
