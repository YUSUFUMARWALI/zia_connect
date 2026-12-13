import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/utils/validators.dart';

import '../helpers/fakes.dart';

void main() {
  const l10n = englishLocalizations;

  group('FormValidators', () {
    test('rejects an empty email', () {
      expect(FormValidators.email('', l10n), l10n.validationRequired);
      expect(FormValidators.email(null, l10n), l10n.validationRequired);
    });

    test('rejects a malformed email', () {
      expect(FormValidators.email('not-an-email', l10n), l10n.validationEmail);
      expect(FormValidators.email('a@b', l10n), l10n.validationEmail);
    });

    test('accepts a normal email', () {
      expect(FormValidators.email('passenger@example.com', l10n), isNull);
    });

    test('requires a password of at least six characters', () {
      expect(FormValidators.password('123', l10n), l10n.validationPasswordShort);
      expect(FormValidators.password('123456', l10n), isNull);
    });

    test('confirms the password', () {
      expect(
        FormValidators.confirmPassword('abcdef', 'abcdeg', l10n),
        l10n.validationPasswordMismatch,
      );
      expect(FormValidators.confirmPassword('abcdef', 'abcdef', l10n), isNull);
    });

    test('phone is optional but must look valid', () {
      expect(FormValidators.phone('', l10n), isNull);
      expect(FormValidators.phone('08012345678', l10n), isNull);
      expect(FormValidators.phone('+234 801 234 5678', l10n), isNull);
      expect(FormValidators.phone('abc', l10n), l10n.validationPhone);
    });

    test('name needs at least two characters', () {
      expect(FormValidators.name('A', l10n), l10n.validationNameShort);
      expect(FormValidators.name('Aisha', l10n), isNull);
    });

    test('description needs detail and a limit', () {
      expect(FormValidators.description('short', l10n), l10n.validationDescriptionShort);
      expect(FormValidators.description('A black bag with a blue tag', l10n), isNull);
      expect(
        FormValidators.maxLength('x' * 20, 10, l10n),
        l10n.validationTooLong,
      );
    });
  });
}
