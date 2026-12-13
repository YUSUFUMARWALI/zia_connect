import 'qr_payload.dart';

/// Result of asking the server to redeem a pass.
///
/// There is no local success path. A pass is redeemed only when trusted
/// backend code returns a redemption for the scanned nonce.
class QrRedemptionResult {
  const QrRedemptionResult._({
    required this.redeemed,
    this.passId,
    this.errorCode,
  });

  /// The server refused, or the client has no provider configured.
  const QrRedemptionResult.refused([String? errorCode])
    : this._(redeemed: false, errorCode: errorCode ?? 'server-required');

  /// The server confirmed the redemption.
  const QrRedemptionResult.confirmed({required String passId})
    : this._(redeemed: true, passId: passId);

  final bool redeemed;
  final String? passId;
  final String? errorCode;
}

/// Sends a scanned pass to the trusted backend.
///
/// The client cannot redeem a pass. It cannot write `qr_passes`,
/// `qr_redeem_nonces` or `qr_redemptions`; the rules deny every client write.
abstract class QrRedemptionClient {
  Future<QrRedemptionResult> redeem(QrPayload payload);
}

/// The client used until a redemption provider and its credentials are
/// approved. It never reports a redemption.
class UnconfiguredQrRedemptionClient implements QrRedemptionClient {
  const UnconfiguredQrRedemptionClient();

  @override
  Future<QrRedemptionResult> redeem(QrPayload payload) async {
    return const QrRedemptionResult.refused('qr-redemption-not-configured');
  }
}
