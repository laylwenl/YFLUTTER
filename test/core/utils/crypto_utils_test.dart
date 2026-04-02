import 'package:flutter_test/flutter_test.dart';
import 'package:y_flutter/app/core/utils/crypto_utils.dart';

void main() {
  group('CryptoUtils Test', () {
    const testString = 'hello world';

    test('md5Hash should return correct hash', () {
      final hash = CryptoUtils.md5Hash(testString);
      expect(hash, '5eb63bbbe01eeed093cb22bb8f5acdc3');
    });

    test('sha256Hash should return correct hash', () {
      final hash = CryptoUtils.sha256Hash(testString);
      expect(hash, 'b94d27b9934d3e08a52e52d7da7dabfac484efe37a5380ee9088f7ace2efcde9');
    });

    test('base64Encode and Decode should referse correctly', () {
      final encoded = CryptoUtils.base64Encode(testString);
      expect(encoded, 'aGVsbG8gd29ybGQ=');

      final decoded = CryptoUtils.base64Decode(encoded);
      expect(decoded, testString);
    });
  });
}
