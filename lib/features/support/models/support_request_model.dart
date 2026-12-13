import 'dart:math';

import '../../../core/localization/app_localizations.dart';

/// Enquiry categories a passenger can choose for a support request.
enum SupportCategory {
  flight('flight'),
  baggage('baggage'),
  terminal('terminal'),
  accessibility('accessibility'),
  lostItem('lost_item'),
  feedback('feedback'),
  complaint('complaint');

  const SupportCategory(this.id);

  /// Value stored in Firestore. The rules accept only these values.
  final String id;

  String label(AppLocalizations l10n) {
    return switch (this) {
      SupportCategory.flight => l10n.supportCategoryFlight,
      SupportCategory.baggage => l10n.supportCategoryBaggage,
      SupportCategory.terminal => l10n.supportCategoryTerminal,
      SupportCategory.accessibility => l10n.supportCategoryAccessibility,
      SupportCategory.lostItem => l10n.supportCategoryLostItem,
      SupportCategory.feedback => l10n.supportCategoryFeedback,
      SupportCategory.complaint => l10n.supportCategoryComplaint,
    };
  }

  static SupportCategory fromId(String? id) {
    for (final category in SupportCategory.values) {
      if (category.id == id) return category;
    }
    return SupportCategory.feedback;
  }
}

/// Work status of a support request. Only airport staff change it.
enum SupportRequestStatus {
  submitted('submitted'),
  inReview('in_review'),
  resolved('resolved'),
  closed('closed');

  const SupportRequestStatus(this.id);

  final String id;

  bool get isOpen =>
      this == SupportRequestStatus.submitted ||
      this == SupportRequestStatus.inReview;

  String label(AppLocalizations l10n) {
    return switch (this) {
      SupportRequestStatus.submitted => l10n.statusSubmitted,
      SupportRequestStatus.inReview => l10n.statusInReview,
      SupportRequestStatus.resolved => l10n.statusResolved,
      SupportRequestStatus.closed => l10n.statusClosed,
    };
  }

  static SupportRequestStatus fromId(String? id) {
    for (final status in SupportRequestStatus.values) {
      if (status.id == id) return status;
    }
    return SupportRequestStatus.submitted;
  }
}

/// One support request, as stored in `support_requests`.
class SupportRequest {
  const SupportRequest({
    required this.id,
    required this.reference,
    required this.category,
    required this.subject,
    required this.description,
    required this.status,
    this.contactPhone = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String reference;
  final SupportCategory category;
  final String subject;
  final String description;
  final SupportRequestStatus status;
  final String contactPhone;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory SupportRequest.fromMap(String id, Map<String, dynamic> map) {
    return SupportRequest(
      id: id,
      reference: (map['reference'] as String?) ?? id,
      category: SupportCategory.fromId(map['category'] as String?),
      subject: (map['subject'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      status: SupportRequestStatus.fromId(map['status'] as String?),
      contactPhone: (map['contactPhone'] as String?) ?? '',
      createdAt: _asDate(map['createdAt']),
      updatedAt: _asDate(map['updatedAt']),
    );
  }

  static DateTime? _asDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      final dynamic timestamp = value;
      final converted = timestamp.toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      return null;
    }
    return null;
  }
}

/// Limits shared by the form and the security rules.
class SupportRequestRules {
  SupportRequestRules._();

  static const int maxSubject = 120;
  static const int minSubject = 5;
  static const int maxDescription = 1000;
  static const int minDescription = 20;
  static const int maxReference = 24;

  static String? subjectError(String? value, AppLocalizations l10n) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return l10n.validationRequired;
    if (text.length < minSubject) return l10n.supportSubjectShort;
    if (text.length > maxSubject) return l10n.validationTooLong;
    return null;
  }

  static String? descriptionError(String? value, AppLocalizations l10n) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return l10n.validationRequired;
    if (text.length < minDescription) return l10n.validationDescriptionShort;
    if (text.length > maxDescription) return l10n.validationTooLong;
    return null;
  }
}

const String _referenceAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

/// Builds a request reference such as `ZIA-M9K2QX4T-7QX4`.
///
/// The time part keeps references in order. The random part makes a collision
/// unlikely, and the rules refuse a second document with the same reference.
String generateSupportReference({DateTime? now, Random? random}) {
  final clock = now ?? DateTime.now();
  final source = random ?? Random.secure();
  final stamp = clock.millisecondsSinceEpoch
      .toRadixString(36)
      .toUpperCase()
      .padLeft(8, '0');
  final tail = String.fromCharCodes(
    List<int>.generate(
      4,
      (_) => _referenceAlphabet.codeUnitAt(
        source.nextInt(_referenceAlphabet.length),
      ),
    ),
  );
  return 'ZIA-$stamp-$tail';
}

final RegExp _referencePattern = RegExp(r'^ZIA-[0-9A-Z]{8}-[0-9A-Z]{4}$');

bool isValidSupportReference(String value) =>
    _referencePattern.hasMatch(value) && value.length <= SupportRequestRules.maxReference;
