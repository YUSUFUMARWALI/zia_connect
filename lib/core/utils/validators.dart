import '../localization/app_localizations.dart';

/// Shared form validation. All messages are translated.
class FormValidators {
  FormValidators._();

  static final RegExp _email = RegExp(
    r'^[\w.+-]+@[\w-]+\.[\w.-]{2,}$',
  );

  static final RegExp _phone = RegExp(r'^\+?[0-9\s-]{7,16}$');

  static String? requiredField(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validationRequired;
    }
    return null;
  }

  static String? name(String? value, AppLocalizations l10n) {
    final empty = requiredField(value, l10n);
    if (empty != null) return empty;
    if (value!.trim().length < 2) return l10n.validationNameShort;
    if (value.trim().length > 80) return l10n.validationTooLong;
    return null;
  }

  static String? email(String? value, AppLocalizations l10n) {
    final empty = requiredField(value, l10n);
    if (empty != null) return empty;
    if (!_email.hasMatch(value!.trim())) return l10n.validationEmail;
    return null;
  }

  static String? password(String? value, AppLocalizations l10n) {
    final empty = requiredField(value, l10n);
    if (empty != null) return empty;
    if (value!.length < 6) return l10n.validationPasswordShort;
    return null;
  }

  static String? confirmPassword(
    String? value,
    String original,
    AppLocalizations l10n,
  ) {
    final empty = requiredField(value, l10n);
    if (empty != null) return empty;
    if (value != original) return l10n.validationPasswordMismatch;
    return null;
  }

  /// Phone numbers are optional for passengers, but must look valid if given.
  static String? phone(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) return null;
    if (!_phone.hasMatch(value.trim())) return l10n.validationPhone;
    return null;
  }

  static String? description(String? value, AppLocalizations l10n) {
    final empty = requiredField(value, l10n);
    if (empty != null) return empty;
    if (value!.trim().length < 10) return l10n.validationDescriptionShort;
    if (value.trim().length > 1000) return l10n.validationTooLong;
    return null;
  }

  static String? maxLength(
    String? value,
    int max,
    AppLocalizations l10n,
  ) {
    if (value != null && value.trim().length > max) {
      return l10n.validationTooLong;
    }
    return null;
  }
}
