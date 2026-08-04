import 'package:flutter_test/flutter_test.dart';
import 'package:skilllink/utils/ph_phone_validator.dart';

void main() {
  group('PhoneValidator', () {
    test('accepts valid Philippine mobile numbers', () {
      expect(PhoneValidator.validate('09171234567'), isNull);
      expect(PhoneValidator.validate('+639171234567'), isNull);
      expect(PhoneValidator.validate('639171234567'), isNull);
    });

    test('rejects invalid Philippine phone numbers', () {
      expect(PhoneValidator.validate('0917-123-4567'), isNotNull);
      expect(PhoneValidator.validate('12345'), isNotNull);
      expect(PhoneValidator.validate('001122334455'), isNotNull);
    });
  });
}
