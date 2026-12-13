/// A ground transport provider published by airport staff.
///
/// The app never shows a driver, fare or availability that the airport has not
/// published.
class TransportProviderModel {
  const TransportProviderModel({
    required this.id,
    required this.name,
    this.vehicleCategory = '',
    this.contactPhone,
    this.serviceArea,
    this.notes = '',
    this.verified = false,
  });

  final String id;
  final String name;
  final String vehicleCategory;
  final String? contactPhone;
  final String? serviceArea;
  final String notes;
  final bool verified;

  bool get hasContact => (contactPhone ?? '').isNotEmpty;

  factory TransportProviderModel.fromMap(String id, Map<String, dynamic> map) {
    return TransportProviderModel(
      id: id,
      name: (map['name'] ?? map['companyName'] as String?)?.trim() ?? '',
      vehicleCategory:
          ((map['vehicleCategory'] ?? map['vehicleType']) as String?)?.trim() ??
          '',
      contactPhone: (map['contactPhone'] ?? map['phone'] as String?)?.trim(),
      serviceArea: (map['serviceArea'] as String?)?.trim(),
      notes: (map['notes'] as String?)?.trim() ?? '',
      verified: (map['verified'] as bool?) ?? false,
    );
  }
}
