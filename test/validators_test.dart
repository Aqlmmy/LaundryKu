import 'package:flutter_test/flutter_test.dart';
import 'package:laundryku/shared/helpers/validators.dart';

void main() {
  group('Validators.validateIndonesianPhone', () {
    test('returns error when empty', () {
      expect(Validators.validateIndonesianPhone(''), isNotNull);
      expect(Validators.validateIndonesianPhone('   '), isNotNull);
      expect(Validators.validateIndonesianPhone(null), isNotNull);
    });

    test('returns error for invalid phone format', () {
      expect(Validators.validateIndonesianPhone('12345'), isNotNull);
      expect(Validators.validateIndonesianPhone('07123456789'), isNotNull);
      expect(Validators.validateIndonesianPhone('0812'), isNotNull);
    });

    test('returns null for valid Indonesian phone formats', () {
      expect(Validators.validateIndonesianPhone('081234567890'), isNull);
      expect(Validators.validateIndonesianPhone('+6281234567890'), isNull);
      expect(Validators.validateIndonesianPhone('6281234567890'), isNull);
      expect(Validators.validateIndonesianPhone('81234567890'), isNull);
      expect(Validators.validateIndonesianPhone('0812-3456-7890'), isNull);
    });
  });

  group('Validators.normalizeToInternational', () {
    test('normalizes various Indonesian prefixes to +62', () {
      expect(
        Validators.normalizeToInternational('081234567890'),
        '+6281234567890',
      );
      expect(
        Validators.normalizeToInternational('81234567890'),
        '+6281234567890',
      );
      expect(
        Validators.normalizeToInternational('6281234567890'),
        '+6281234567890',
      );
      expect(
        Validators.normalizeToInternational('+6281234567890'),
        '+6281234567890',
      );
      expect(
        Validators.normalizeToInternational('0812 3456-7890'),
        '+6281234567890',
      );
    });
  });

  group('Validators.validateOtp', () {
    test('validates 6-digit OTP code', () {
      expect(Validators.validateOtp(''), isNotNull);
      expect(Validators.validateOtp('12345'), isNotNull);
      expect(Validators.validateOtp('12345a'), isNotNull);
      expect(Validators.validateOtp('123456'), isNull);
    });
  });
}
