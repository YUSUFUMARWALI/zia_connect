import '../models/money.dart';

/// Lifecycle of one payment.
///
/// The client only reads this value. Only trusted backend code, after it
/// verifies the provider, may move a payment to [paid] or [refunded].
enum PaymentStatus {
  created,
  pending,
  paid,
  failed,
  cancelled,
  refunded;

  static PaymentStatus? fromValue(String? value) {
    for (final status in PaymentStatus.values) {
      if (status.name == value) return status;
    }
    return null;
  }

  /// Allowed next states. A terminal state moves nowhere.
  Set<PaymentStatus> get nextStates => switch (this) {
    PaymentStatus.created => {PaymentStatus.pending, PaymentStatus.cancelled},
    PaymentStatus.pending => {
      PaymentStatus.paid,
      PaymentStatus.failed,
      PaymentStatus.cancelled,
    },
    PaymentStatus.paid => {PaymentStatus.refunded},
    PaymentStatus.failed => {PaymentStatus.pending},
    PaymentStatus.cancelled => const <PaymentStatus>{},
    PaymentStatus.refunded => const <PaymentStatus>{},
  };

  bool canMoveTo(PaymentStatus next) => nextStates.contains(next);

  bool get isTerminal => nextStates.isEmpty;
}

/// One payment request. Amounts are integer minor units.
class PaymentIntent {
  const PaymentIntent({
    required this.reference,
    required this.money,
    required this.status,
    required this.idempotencyKey,
    this.ownerUid = '',
    this.createdAt,
  });

  final String reference;
  final Money money;
  final PaymentStatus status;

  /// Client-generated key. The server uses it to reject a duplicate request.
  final String idempotencyKey;
  final String ownerUid;
  final DateTime? createdAt;

  /// Reads a payment document. Returns null when a required value is invalid,
  /// so bad data is never shown as a real payment.
  static PaymentIntent? fromMap(String id, Map<String, dynamic>? map) {
    if (map == null || id.isEmpty) return null;
    final money = Money.fromMap(map);
    final status = PaymentStatus.fromValue(map['status'] as String?);
    final idempotencyKey = map['idempotencyKey'];
    if (money == null || status == null || idempotencyKey is! String) {
      return null;
    }
    if (idempotencyKey.isEmpty || idempotencyKey.length > 80) return null;

    return PaymentIntent(
      reference: (map['reference'] as String?) ?? id,
      money: money,
      status: status,
      idempotencyKey: idempotencyKey,
      ownerUid: (map['ownerUid'] as String?) ?? '',
      createdAt: _date(map['createdAt']),
    );
  }

  static DateTime? _date(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}

/// Why a payment request cannot be started.
enum PaymentRequestError {
  amountInvalid,
  currencyInvalid,
  idempotencyKeyInvalid,
  referenceInvalid,
  none,
}

/// Validates a payment request before any network call.
///
/// The same rules run again in trusted backend code. The client check only
/// gives fast feedback; it is not the authority.
PaymentRequestError validatePaymentRequest({
  required int amountMinor,
  required String currency,
  required String idempotencyKey,
  required String reference,
}) {
  final money = Money(amountMinor: amountMinor, currency: currency);
  if (!money.isValid) {
    return Money.supportedCurrencies.contains(currency.toUpperCase())
        ? PaymentRequestError.amountInvalid
        : PaymentRequestError.currencyInvalid;
  }
  if (idempotencyKey.length < 8 || idempotencyKey.length > 80) {
    return PaymentRequestError.idempotencyKeyInvalid;
  }
  if (!RegExp(r'^[A-Za-z0-9_-]{4,40}$').hasMatch(reference)) {
    return PaymentRequestError.referenceInvalid;
  }
  return PaymentRequestError.none;
}
