import '../../../core/localization/app_localizations.dart';

/// Airport guide categories.
enum GuideCategory {
  terminal,
  checkIn,
  departures,
  arrivals,
  baggage,
  security,
  facilities,
  prayer,
  accessibility,
  transport,
  shops,
  emergency,
  other;

  static GuideCategory fromValue(String? value) {
    return GuideCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => GuideCategory.other,
    );
  }

  String label(AppLocalizations l10n) {
    return switch (this) {
      GuideCategory.terminal => l10n.categoryTerminal,
      GuideCategory.checkIn => l10n.categoryCheckIn,
      GuideCategory.departures => l10n.categoryDepartures,
      GuideCategory.arrivals => l10n.categoryArrivals,
      GuideCategory.baggage => l10n.categoryBaggage,
      GuideCategory.security => l10n.categorySecurity,
      GuideCategory.facilities => l10n.categoryFacilities,
      GuideCategory.prayer => l10n.categoryPrayer,
      GuideCategory.accessibility => l10n.categoryAccessibility,
      GuideCategory.transport => l10n.categoryTransport,
      GuideCategory.shops => l10n.categoryShops,
      GuideCategory.emergency => l10n.categoryEmergency,
      GuideCategory.other => l10n.categoryOther,
    };
  }
}

/// One airport guide entry in the `airport_services` collection.
///
/// Locations and distances are shown only when staff publish them. The app
/// never invents a map position.
class AirportGuideModel {
  const AirportGuideModel({
    required this.id,
    required this.title,
    required this.description,
    this.category = GuideCategory.other,
    this.location,
    this.verified = false,
    this.order = 0,
  });

  final String id;
  final String title;
  final String description;
  final GuideCategory category;
  final String? location;
  final bool verified;
  final int order;

  factory AirportGuideModel.fromMap(String id, Map<String, dynamic> map) {
    return AirportGuideModel(
      id: id,
      title: (map['title'] as String?)?.trim() ?? '',
      description:
          ((map['description'] ?? map['body']) as String?)?.trim() ?? '',
      category: GuideCategory.fromValue(map['category'] as String?),
      location: (map['location'] as String?)?.trim(),
      verified: (map['verified'] as bool?) ?? false,
      order: (map['order'] as num?)?.toInt() ?? 0,
    );
  }
}
