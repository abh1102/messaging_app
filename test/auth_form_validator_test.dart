import 'package:flutter_test/flutter_test.dart';
import 'package:messaging_app/features/auth/domain/validators/auth_form_validator.dart';

void main() {
  group('AuthFormValidator', () {
    test('requires values for required fields', () {
      expect(AuthFormValidator.requiredText('  ', 'Name'), isNotNull);
      expect(AuthFormValidator.requiredText('Saanbit User', 'Name'), isNull);
    });

    test('validates email format', () {
      expect(AuthFormValidator.email('not-an-email'), isNotNull);
      expect(AuthFormValidator.email('user@example.com'), isNull);
    });

    test('accepts phone numbers with 7 to 15 digits', () {
      expect(AuthFormValidator.phone('123-4567'), isNull);
      expect(AuthFormValidator.phone('123456'), isNotNull);
      expect(AuthFormValidator.phone('1234567890123456'), isNotNull);
    });

    test('requires passwords to match', () {
      expect(
        AuthFormValidator.confirmPassword('different', 'password'),
        isNotNull,
      );
      expect(AuthFormValidator.confirmPassword('password', 'password'), isNull);
    });
  });
}
