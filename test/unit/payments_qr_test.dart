import 'package:flutter_test/flutter_test.dart';
import 'package:zia_connect/core/errors/app_exception.dart';
import 'package:zia_connect/core/models/money.dart';
import 'package:zia_connect/core/payments/payment_models.dart';
import 'package:zia_connect/core/payments/payment_repository.dart';
import 'package:zia_connect/core/payments/qr_payload.dart';

void main() {
  group('Money', () {
    test('stores integer minor units and formats naira', () {
      const money = Money(amountMinor: 1250);
      expect(money.isValid, isTrue);
      expect(money.amountMajor, 12.5);
      expect(money.display, 'NGN 12.50');
      expect(const Money(amountMinor: 125000).display, 'NGN 1,250.00');
      expect(money.toMap(), {'amountMinor': 1250, 'currency': 'NGN'});
    });

    test('refuses zero, negative and unknown currency', () {
      expect(const Money(amountMinor: 0).isValid, isFalse);
      expect(const Money(amountMinor: -1).isValid, isFalse);
      expect(const Money(amountMinor: 100, currency: 'USD').isValid, isFalse);
      expect(
        const Money(amountMinor: Money.maxAmountMinor + 1).isValid,
        isFalse,
      );
    });

    test('reads only a valid stored map', () {
      expect(
        Money.fromMap({'amountMinor': 500, 'currency': 'NGN'})?.amountMinor,
        500,
      );
      expect(Money.fromMap({'amountMinor': 12.5, 'currency': 'NGN'}), isNull);
      expect(Money.fromMap({'amountMinor': 500, 'currency': 'USD'}), isNull);
      expect(Money.fromMap(null), isNull);
    });
  });

  group('Payment lifecycle', () {
    test('follows the allowed transitions', () {
      expect(PaymentStatus.created.canMoveTo(PaymentStatus.pending), isTrue);
      expect(PaymentStatus.pending.canMoveTo(PaymentStatus.paid), isTrue);
      expect(PaymentStatus.paid.canMoveTo(PaymentStatus.refunded), isTrue);
      expect(PaymentStatus.paid.canMoveTo(PaymentStatus.pending), isFalse);
      expect(PaymentStatus.refunded.isTerminal, isTrue);
    });

    test('validates a payment request before any network call', () {
      expect(
        validatePaymentRequest(
          amountMinor: 1250,
          currency: 'NGN',
          idempotencyKey: 'idem-12345678',
          reference: 'ZIA-PAY-1',
        ),
        PaymentRequestError.none,
      );
      expect(
        validatePaymentRequest(
          amountMinor: 0,
          currency: 'NGN',
          idempotencyKey: 'idem-12345678',
          reference: 'ZIA-PAY-1',
        ),
        PaymentRequestError.amountInvalid,
      );
      expect(
        validatePaymentRequest(
          amountMinor: 100,
          currency: 'USD',
          idempotencyKey: 'idem-12345678',
          reference: 'ZIA-PAY-1',
        ),
        PaymentRequestError.currencyInvalid,
      );
      expect(
        validatePaymentRequest(
          amountMinor: 100,
          currency: 'NGN',
          idempotencyKey: 'short',
          reference: 'ZIA-PAY-1',
        ),
        PaymentRequestError.idempotencyKeyInvalid,
      );
      expect(
        validatePaymentRequest(
          amountMinor: 100,
          currency: 'NGN',
          idempotencyKey: 'idem-12345678',
          reference: 'bad ref!',
        ),
        PaymentRequestError.referenceInvalid,
      );
    });

    test('reads a stored payment intent and rejects bad data', () {
      final intent = PaymentIntent.fromMap('pay-1', {
        'reference': 'ZIA-PAY-1',
        'amountMinor': 1250,
        'currency': 'NGN',
        'status': 'pending',
        'idempotencyKey': 'idem-12345678',
        'ownerUid': 'uid-a',
      });
      expect(intent, isNotNull);
      expect(intent!.money.amountMinor, 1250);
      expect(intent.status, PaymentStatus.pending);

      expect(
        PaymentIntent.fromMap('pay-2', {
          'amountMinor': 1250,
          'currency': 'NGN',
          'status': 'unknown',
          'idempotencyKey': 'idem-12345678',
        }),
        isNull,
      );
      expect(
        PaymentIntent.fromMap('pay-3', {
          'amountMinor': 1250,
          'currency': 'NGN',
          'status': 'pending',
        }),
        isNull,
      );
    });

    test('the unconfigured repository refuses and never fakes success', () async {
      const repository = UnconfiguredPaymentRepository();

      await expectLater(
        repository.initiate(
          reference: 'ZIA-PAY-1',
          amountMinor: 1250,
          currency: 'NGN',
          idempotencyKey: 'idem-12345678',
        ),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            'payment-provider-not-approved',
          ),
        ),
      );

      // An invalid input is reported as an input problem.
      await expectLater(
        repository.initiate(
          reference: 'ZIA-PAY-1',
          amountMinor: 0,
          currency: 'NGN',
          idempotencyKey: 'idem-12345678',
        ),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppErrorKind.invalidInput,
          ),
        ),
      );

      await expectLater(
        repository.verify('ZIA-PAY-1'),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('QR payload', () {
    final issued = DateTime.utc(2026, 12, 12, 8);
    final expires = issued.add(const Duration(minutes: 5));

    String encode({
      String ownerUid = 'uid-a',
      DateTime? issuedAt,
      DateTime? expiresAt,
      String signature = 'signature-value',
      int version = 1,
      String nonce = 'nonce-123456',
    }) {
      return '{"v":$version,"id":"pass-1","ownerUid":"$ownerUid",'
          '"iat":${(issuedAt ?? issued).millisecondsSinceEpoch},'
          '"exp":${(expiresAt ?? expires).millisecondsSinceEpoch},'
          '"nonce":"$nonce","sig":"$signature"}';
    }

    test('parses a valid payload', () {
      final payload = QrPayload.tryParse(encode());
      expect(payload, isNotNull);
      expect(payload!.id, 'pass-1');
      expect(payload.ownerUid, 'uid-a');
    });

    test('rejects malformed and unknown-version payloads', () {
      expect(QrPayload.tryParse('not json'), isNull);
      expect(QrPayload.tryParse('[]'), isNull);
      expect(QrPayload.tryParse(encode(version: 2)), isNull);
      expect(QrPayload.tryParse(encode(signature: '')), isNull);
      expect(
        QrPayload.tryParse(encode(expiresAt: issued)),
        isNull,
      );
    });

    test('checks time, owner and signature presence only', () {
      final payload = QrPayload.tryParse(encode())!;

      expect(
        payload.check(now: issued.add(const Duration(minutes: 1))),
        QrCheck.validShape,
      );
      expect(
        payload.check(now: issued.add(const Duration(minutes: 6))),
        QrCheck.expired,
      );
      expect(
        payload.check(now: issued.subtract(const Duration(minutes: 1))),
        QrCheck.notYetValid,
      );
      expect(
        payload.check(
          now: issued.add(const Duration(minutes: 1)),
          expectedOwnerUid: 'uid-z',
        ),
        QrCheck.wrongOwner,
      );
    });

    test('round-trips to the text the server verifies', () {
      final payload = QrPayload.tryParse(encode())!;
      final again = QrPayload.tryParse(payload.toSignedJson());
      expect(again?.signature, payload.signature);
      expect(again?.nonce, payload.nonce);
    });
  });
}
