/// A monetary amount in integer minor units.
///
/// Money is never stored as a floating-point value. One naira is 100 kobo, so
/// NGN 12.50 is `amountMinor: 1250`. The airport accepts naira only at this
/// stage, so an unknown currency is rejected instead of guessed.
class Money {
  const Money({required this.amountMinor, this.currency = defaultCurrency});

  static const String defaultCurrency = 'NGN';

  /// Currencies the payment architecture accepts.
  static const Set<String> supportedCurrencies = {'NGN'};

  /// Largest accepted amount: NGN 1,000,000.00 in minor units.
  static const int maxAmountMinor = 100000000;

  final int amountMinor;
  final String currency;

  bool get isValid =>
      amountMinor > 0 &&
      amountMinor <= maxAmountMinor &&
      supportedCurrencies.contains(currency.toUpperCase());

  /// True for a whole number of naira, which the UI may show without kobo.
  bool get isWholeUnit => amountMinor % 100 == 0;

  double get amountMajor => amountMinor / 100;

  /// Reads `amountMinor` and `currency` from a stored map, if both are valid.
  static Money? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    final raw = map['amountMinor'];
    final currency = map['currency'];
    if (raw is! int || currency is! String) return null;
    final money = Money(amountMinor: raw, currency: currency);
    return money.isValid ? money : null;
  }

  Map<String, dynamic> toMap() => {
    'amountMinor': amountMinor,
    'currency': currency.toUpperCase(),
  };

  /// Display text, for example `NGN 1,250.00`.
  String get display {
    final units = amountMinor ~/ 100;
    final minor = amountMinor.abs() % 100;
    final grouped = _group(units);
    return '$currency $grouped.${minor.toString().padLeft(2, '0')}';
  }

  static String _group(int value) {
    final text = value.abs().toString();
    final buffer = StringBuffer();
    for (var index = 0; index < text.length; index++) {
      if (index > 0 && (text.length - index) % 3 == 0) buffer.write(',');
      buffer.write(text[index]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }

  @override
  String toString() => 'Money(${toMap()})';
}
