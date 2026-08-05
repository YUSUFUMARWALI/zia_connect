class TaxiModel {
  final String id;
  final String driverName;
  final String vehicleNumber;
  final String vehicleType;
  final String phoneNumber;
  final double rating;
  final bool available;
  final double farePerKm;

  const TaxiModel({
    required this.id,
    required this.driverName,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.phoneNumber,
    required this.rating,
    required this.available,
    required this.farePerKm,
  });

  factory TaxiModel.fromJson(Map<String, dynamic> json) {
    return TaxiModel(
      id: json['id'],
      driverName: json['driverName'],
      vehicleNumber: json['vehicleNumber'],
      vehicleType: json['vehicleType'],
      phoneNumber: json['phoneNumber'],
      rating: (json['rating'] as num).toDouble(),
      available: json['available'],
      farePerKm: (json['farePerKm'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driverName': driverName,
      'vehicleNumber': vehicleNumber,
      'vehicleType': vehicleType,
      'phoneNumber': phoneNumber,
      'rating': rating,
      'available': available,
      'farePerKm': farePerKm,
    };
  }
}
