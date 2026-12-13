import 'dart:convert';

/// Result of checking a scanned QR payload on the client.
///
/// The client can reject a clearly bad pass, but it cannot approve one. Only
/// trusted backend code verifies the signature, the owner and the replay
/// state.
enum QrCheck {
  validShape,
  malformed,
  missingSignature,
  expired,
  notYetValid,
  wrongOwner,
  unknownVersion,
}

/// A QR pass payload.
///
/// Shape: `{v: 1, id, ownerUid, iat, exp, nonce, sig}`. `sig` is an HMAC made
/// on the server with a secret the client never holds. The client checks the
/// shape, the time window and the owner only, then asks the server to verify.
class QrPayload {
  const QrPayload({
    required this.id,
    required this.ownerUid,
    required this.issuedAt,
    required this.expiresAt,
    required this.nonce,
    required this.signature,
  });

  static const int currentVersion = 1;

  final String id;
  final String ownerUid;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String nonce;
  final String signature;

  /// Parses the JSON text of a scanned code. Returns null on bad input.
  static QrPayload? tryParse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      if (decoded['v'] != currentVersion) return null;

      final id = decoded['id'];
      final ownerUid = decoded['ownerUid'];
      final nonce = decoded['nonce'];
      final signature = decoded['sig'];
      final issued = _time(decoded['iat']);
      final expires = _time(decoded['exp']);

      if (id is! String || id.isEmpty || id.length > 64) return null;
      if (ownerUid is! String || ownerUid.isEmpty || ownerUid.length > 128) {
        return null;
      }
      if (nonce is! String || nonce.length < 8 || nonce.length > 64) return null;
      if (signature is! String || signature.isEmpty) return null;
      if (issued == null || expires == null) return null;
      if (!expires.isAfter(issued)) return null;

      return QrPayload(
        id: id,
        ownerUid: ownerUid,
        issuedAt: issued,
        expiresAt: expires,
        nonce: nonce,
        signature: signature,
      );
    } catch (_) {
      return null;
    }
  }

  static DateTime? _time(Object? value) {
    if (value is! int) return null;
    return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
  }

  /// Client-side check. It never approves a pass; the server does that.
  QrCheck check({required DateTime now, String? expectedOwnerUid}) {
    if (signature.isEmpty) return QrCheck.missingSignature;
    if (now.isBefore(issuedAt)) return QrCheck.notYetValid;
    if (!now.isBefore(expiresAt)) return QrCheck.expired;
    if (expectedOwnerUid != null && expectedOwnerUid != ownerUid) {
      return QrCheck.wrongOwner;
    }
    return QrCheck.validShape;
  }

  /// Text that must be sent to the server for the real check.
  String toSignedJson() => jsonEncode({
    'v': currentVersion,
    'id': id,
    'ownerUid': ownerUid,
    'iat': issuedAt.toUtc().millisecondsSinceEpoch,
    'exp': expiresAt.toUtc().millisecondsSinceEpoch,
    'nonce': nonce,
    'sig': signature,
  });
}
