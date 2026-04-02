import 'package:flutter_test/flutter_test.dart';
import 'package:y_flutter/app/core/utils/string_utils.dart';

void main() {
  group('StringUtils Test', () {
    test('capitalize should work', () {
      expect(StringUtils.capitalize('hello'), 'Hello');
      expect(StringUtils.capitalize(''), '');
    });

    test('toSnakeCase should work', () {
      expect(StringUtils.toSnakeCase('helloWorldApp'), 'hello_world_app');
    });

    test('toCamelCase should work', () {
      expect(StringUtils.toCamelCase('hello_world_app'), 'helloWorldApp');
    });

    test('truncate should work', () {
      expect(StringUtils.truncate('hello world', 5), 'hello...');
      expect(StringUtils.truncate('hello', 10), 'hello');
    });

    test('maskPhone should work', () {
      expect(StringUtils.maskPhone('13812345678'), '138****5678');
      expect(StringUtils.maskPhone('123'), '123'); // ignore invalid length
    });

    test('maskEmail should work', () {
      expect(StringUtils.maskEmail('test@example.com'), 't***t@example.com');
      expect(StringUtils.maskEmail('a@b.c'), 'a@b.c'); // less than 3 chars in name
    });

    test('isBlank should work', () {
      expect(StringUtils.isBlank(''), true);
      expect(StringUtils.isBlank('   '), true);
      expect(StringUtils.isBlank(null), true);
      expect(StringUtils.isBlank(' a '), false);
    });

    test('removeWhitespace should work', () {
      expect(StringUtils.removeWhitespace(' h e l l o '), 'hello');
    });

    test('formatNumber should work', () {
      expect(StringUtils.formatNumber(1234567.89), '1,234,567.89');
      expect(StringUtils.formatNumber(123), '123');
    });
  });
}
