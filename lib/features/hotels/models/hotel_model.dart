/// A hotel published by airport staff in the `hotels` collection.
///
/// Only verified records are listed. Prices are shown only when the airport
/// publishes them; the app never invents a price.
class HotelModel {
  const HotelModel({
    required this.id,
    required this.name,
    this.description = '',
    this.address = '',
    this.contactPhone,
    this.contactEmail,
    this.facilities = const [],
    this.priceFrom,
    this.imageUrl,
    this.verified = false,
  });

  final String id;
  final String name;
  final String description;
  final String address;
  final String? contactPhone;
  final String? contactEmail;
  final List<String> facilities;
  final double? priceFrom;
  final String? imageUrl;
  final bool verified;

  bool get hasContact =>
      (contactPhone ?? '').isNotEmpty || (contactEmail ?? '').isNotEmpty;

  factory HotelModel.fromMap(String id, Map<String, dynamic> map) {
    final rawFacilities = map['facilities'];
    return HotelModel(
      id: id,
      name: (map['name'] as String?)?.trim() ?? '',
      description: (map['description'] as String?)?.trim() ?? '',
      address: ((map['address'] ?? map['location']) as String?)?.trim() ?? '',
      contactPhone: (map['contactPhone'] as String?)?.trim(),
      contactEmail: (map['contactEmail'] as String?)?.trim(),
      facilities: rawFacilities is List
          ? rawFacilities.whereType<String>().toList()
          : const [],
      priceFrom: (map['priceFrom'] as num?)?.toDouble(),
      imageUrl: map['imageUrl'] as String?,
      verified: (map['verified'] as bool?) ?? false,
    );
  }
}
