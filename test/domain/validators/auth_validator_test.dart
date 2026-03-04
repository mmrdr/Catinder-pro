import 'package:cat_tinder/domain/validators/auth_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AuthValidator validator;

  setUp(() {
    validator = AuthValidator();
  });

  group('Email validation', () {
    test('returns error when email is null', () {
      expect(validator.validateEmail(null), isNotNull);
    });

    test('returns error when email is empty', () {
      expect(validator.validateEmail(''), 'Email is required');
    });

    test('returns error when email is whitespace only', () {
      expect(validator.validateEmail('   '), 'Email is required');
    });

    test('returns error for invalid email without @', () {
      expect(validator.validateEmail('notanemail'), isNotNull);
    });

    test('returns error for email without domain', () {
      expect(validator.validateEmail('user@'), isNotNull);
    });

    test('returns error for email without TLD', () {
      expect(validator.validateEmail('user@domain'), isNotNull);
    });

    test('returns null for valid email', () {
      expect(validator.validateEmail('user@example.com'), isNull);
    });

    test('returns null for email with subdomain', () {
      expect(validator.validateEmail('user@mail.example.com'), isNull);
    });

    test('returns null for email with dots in local part', () {
      expect(validator.validateEmail('first.last@example.com'), isNull);
    });
  });

  group('Password validation', () {
    test('returns error when password is null', () {
      expect(validator.validatePassword(null), isNotNull);
    });

    test('returns error when password is empty', () {
      expect(validator.validatePassword(''), 'Password is required');
    });

    test('returns error when password is too short', () {
      final result = validator.validatePassword('ab1');
      expect(result, contains('at least'));
    });

    test('returns error when password has no digits', () {
      final result = validator.validatePassword('abcdefgh');
      expect(result, contains('digit'));
    });

    test('returns null for valid password', () {
      expect(validator.validatePassword('secret1'), isNull);
    });

    test('returns null for strong password', () {
      expect(validator.validatePassword('MyP4ssw0rd'), isNull);
    });
  });

  group('Name validation', () {
    test('returns error when name is null', () {
      expect(validator.validateName(null), isNotNull);
    });

    test('returns error when name is empty', () {
      expect(validator.validateName(''), 'Name is required');
    });

    test('returns error when name is too short', () {
      expect(validator.validateName('A'), isNotNull);
    });

    test('returns null for valid name', () {
      expect(validator.validateName('Alice'), isNull);
    });
  });

  group('Combined validation', () {
    test('isRegistrationValid returns true for valid inputs', () {
      expect(
        validator.isRegistrationValid(
          email: 'user@example.com',
          password: 'pass123',
          name: 'Alice',
        ),
        isTrue,
      );
    });

    test('isRegistrationValid returns false for invalid email', () {
      expect(
        validator.isRegistrationValid(
          email: 'bad',
          password: 'pass123',
          name: 'Alice',
        ),
        isFalse,
      );
    });

    test('isRegistrationValid returns false for invalid password', () {
      expect(
        validator.isRegistrationValid(
          email: 'user@example.com',
          password: 'no',
          name: 'Alice',
        ),
        isFalse,
      );
    });

    test('isRegistrationValid returns false for invalid name', () {
      expect(
        validator.isRegistrationValid(
          email: 'user@example.com',
          password: 'pass123',
          name: '',
        ),
        isFalse,
      );
    });

    test('isLoginValid returns true for valid inputs', () {
      expect(
        validator.isLoginValid(
          email: 'user@example.com',
          password: 'pass123',
        ),
        isTrue,
      );
    });

    test('isLoginValid returns false for invalid email', () {
      expect(
        validator.isLoginValid(
          email: '',
          password: 'pass123',
        ),
        isFalse,
      );
    });
  });
}
