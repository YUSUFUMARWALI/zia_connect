class HotelModel {
  final String id;
  final String name;
  final String location;
  final String phoneNumber;
  final double rating;
  final double pricePerNight;
  final bool available;
  final String imageUrl;

  const HotelModel({
    required this.id,
    required this.name,
    required this.location,
    required this.phoneNumber,
    required this.rating,
    required this.pricePerNight,
    required this.available,
    required this.imageUrl,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      id: json['id'],
      name: json['name'],
      location: json['location'],
      phoneNumber: json['phoneNumber'],
      rating: (json['rating'] as num).toDouble(),
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
      available: json['available'],
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'phoneNumber': phoneNumber,
      'rating': rating,
      'pricePerNight': pricePerNight,
      'available': available,
      'imageUrl': imageUrl,
    };
  }
}
