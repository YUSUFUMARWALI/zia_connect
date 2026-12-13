import '../errors/app_exception.dart';
import 'payment_models.dart';

/// Payment access for the passenger app.
///
/// No provider is selected yet, so the only implementation refuses every
/// request with `server-required`. It never invents a payment, a balance or a
/// confirmation. A provider adapter must call trusted backend code that
/// verifies the transaction before the payment status changes.
abstract class PaymentRepository {
  Future<PaymentIntent> initiate({
    required String reference,
    required int amountMinor,
    required String currency,
    required String idempotencyKey,
  });

  Future<PaymentIntent> verify(String reference);
}

/// Refuses payment work until a provider and backend are approved.
class UnconfiguredPaymentRepository implements PaymentRepository {
  const UnconfiguredPaymentRepository();

  static const AppException _error = AppException(
    AppErrorKind.unsupportedPlatform,
    code: 'payment-provider-not-approved',
  );

  @override
  Future<PaymentIntent> initiate({
    required String reference,
    required int amountMinor,
    required String currency,
    required String idempotencyKey,
  }) async {
    // Validate first, so a recent call reports the real input problem.
    final problem = validatePaymentRequest(
      amountMinor: amountMinor,
      currency: currency,
      idempotencyKey: idempotencyKey,
      reference: reference,
    );
    if (problem != PaymentRequestError.none) {
      throw const AppException(AppErrorKind.invalidInput);
    }
    throw _error;
  }

  @override
  Future<PaymentIntent> verify(String reference) async {
    throw _error;
  }
}
