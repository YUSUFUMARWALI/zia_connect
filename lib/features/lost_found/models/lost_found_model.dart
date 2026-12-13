import '../../../core/localization/app_localizations.dart';

/// Lost or found report type.
enum LostFoundType {
  lost,
  found;

  static LostFoundType fromValue(String? value) {
    return value == 'found' ? LostFoundType.found : LostFoundType.lost;
  }

  String label(AppLocalizations l10n) {
    return this == LostFoundType.found
        ? l10n.reportTypeFound
        : l10n.reportTypeLost;
  }
}

/// Report status set by airport staff.
enum LostFoundStatus {
  submitted,
  inReview,
  matched,
  closed,
  unknown;

  static LostFoundStatus fromValue(String? value) {
    final normalised = (value ?? '').trim().toLowerCase().replaceAll('_', '');
    return switch (normalised) {
      'submitted' => LostFoundStatus.submitted,
      'inreview' => LostFoundStatus.inReview,
      'matched' => LostFoundStatus.matched,
      'closed' => LostFoundStatus.closed,
      _ => LostFoundStatus.unknown,
    };
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      LostFoundStatus.submitted => l10n.statusSubmitted,
      LostFoundStatus.inReview => l10n.statusInReview,
      LostFoundStatus.matched => l10n.statusMatched,
      LostFoundStatus.closed => l10n.statusClosed,
      LostFoundStatus.unknown => l10n.statusUnknown,
    };
  }
}

/// Item category.
enum LostFoundCategory {
  electronics,
  documents,
  baggage,
  clothing,
  personal,
  other;

  static LostFoundCategory fromValue(String? value) {
    return LostFoundCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => LostFoundCategory.other,
    );
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      LostFoundCategory.electronics => l10n.categoryElectronics,
      LostFoundCategory.documents => l10n.categoryDocuments,
      LostFoundCategory.baggage => l10n.categoryBaggage,
      LostFoundCategory.clothing => l10n.categoryClothing,
      LostFoundCategory.personal => l10n.categoryPersonal,
      LostFoundCategory.other => l10n.categoryOther,
    };
  }
}

/// A private lost-and-found report in `lost_found_reports`.
///
/// Contact details are stored with the report and shown only to airport staff
/// and the passenger who owns the report.
class LostFoundModel {
  const LostFoundModel({
    required this.id,
    required this.reference,
    required this.type,
    required this.category,
    required this.description,
    required this.location,
    required this.incidentDate,
    this.contactName = '',
    this.contactPhone = '',
    this.contactEmail = '',
    this.status = LostFoundStatus.submitted,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String reference;
  final LostFoundType type;
  final LostFoundCategory category;
  final String description;
  final String location;
  final DateTime? incidentDate;
  final String contactName;
  final String contactPhone;
  final String contactEmail;
  final LostFoundStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory LostFoundModel.fromMap(String id, Map<String, dynamic> map) {
    return LostFoundModel(
      id: id,
      reference: (map['reference'] as String?) ?? '',
      type: LostFoundType.fromValue(map['type'] as String?),
      category: LostFoundCategory.fromValue(map['category'] as String?),
      description: (map['description'] as String?)?.trim() ?? '',
      location: (map['location'] as String?)?.trim() ?? '',
      incidentDate: toDate(map['incidentDate']),
      contactName: (map['contactName'] as String?)?.trim() ?? '',
      contactPhone: (map['contactPhone'] as String?)?.trim() ?? '',
      contactEmail: (map['contactEmail'] as String?)?.trim() ?? '',
      status: LostFoundStatus.fromValue(map['status'] as String?),
      createdAt: toDate(map['createdAt']),
      updatedAt: toDate(map['updatedAt']),
    );
  }

  /// Shared Firestore timestamp conversion.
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
