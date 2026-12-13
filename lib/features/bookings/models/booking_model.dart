import '../../../core/localization/app_localizations.dart';

/// Request categories the passenger can track in one list.
enum PassengerRequestType {
  accommodation,
  transport,
  lostFound;

  static PassengerRequestType fromValue(String? value) {
    return switch (value) {
      'transport' => PassengerRequestType.transport,
      'lostFound' || 'lost_found' => PassengerRequestType.lostFound,
      _ => PassengerRequestType.accommodation,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      PassengerRequestType.accommodation => l10n.typeAccommodation,
      PassengerRequestType.transport => l10n.typeTransport,
      PassengerRequestType.lostFound => l10n.typeLostFound,
    };
  }
}

/// Request status values used by the airport.
enum PassengerRequestStatus {
  submitted,
  inReview,
  accepted,
  rejected,
  completed,
  matched,
  closed,
  cancelled,
  unknown;

  static PassengerRequestStatus fromValue(String? value) {
    final normalised = (value ?? '').trim().toLowerCase().replaceAll('_', '');
    return switch (normalised) {
      'submitted' => PassengerRequestStatus.submitted,
      'inreview' => PassengerRequestStatus.inReview,
      'accepted' => PassengerRequestStatus.accepted,
      'rejected' => PassengerRequestStatus.rejected,
      'completed' => PassengerRequestStatus.completed,
      'matched' => PassengerRequestStatus.matched,
      'closed' => PassengerRequestStatus.closed,
      'cancelled' || 'canceled' => PassengerRequestStatus.cancelled,
      _ => PassengerRequestStatus.unknown,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      PassengerRequestStatus.submitted => l10n.statusSubmitted,
      PassengerRequestStatus.inReview => l10n.statusInReview,
      PassengerRequestStatus.accepted => l10n.statusAccepted,
      PassengerRequestStatus.rejected => l10n.statusRejected,
      PassengerRequestStatus.completed => l10n.statusCompleted,
      PassengerRequestStatus.matched => l10n.statusMatched,
      PassengerRequestStatus.closed => l10n.statusClosed,
      PassengerRequestStatus.cancelled => l10n.statusCancelled,
      PassengerRequestStatus.unknown => l10n.statusUnknown,
    };
  }

  bool get isOpen {
    return this == PassengerRequestStatus.submitted ||
        this == PassengerRequestStatus.inReview ||
        this == PassengerRequestStatus.accepted;
  }
}

/// One private request from the passenger history.
class PassengerRequestModel {
  const PassengerRequestModel({
    required this.id,
    required this.reference,
    required this.title,
    required this.type,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.details = const {},
  });

  final String id;
  final String reference;
  final String title;
  final PassengerRequestType type;
  final PassengerRequestStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Field values shown in the details sheet, in display order.
  final Map<String, String> details;

  factory PassengerRequestModel.fromMap({
    required String id,
    required PassengerRequestType type,
    required Map<String, dynamic> map,
    required String title,
    Map<String, String> details = const {},
  }) {
    return PassengerRequestModel(
      id: id,
      reference: (map['reference'] as String?) ?? '',
      title: title,
      type: type,
      status: PassengerRequestStatus.fromValue(map['status'] as String?),
      createdAt: toDate(map['createdAt']),
      updatedAt: toDate(map['updatedAt']),
      details: details,
    );
  }

  static DateTime? toDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value == null) return null;
    try {
      final dynamic timestamp = value;
      return timestamp.toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }
}
