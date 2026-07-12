class LostFoundModel {
  final String id;
  final String item;
  final String location;
  final String status;

  const LostFoundModel({
    required this.id,
    required this.item,
    required this.location,
    required this.status,
  });

  factory LostFoundModel.fromMap(Map<String, dynamic> map) {
    return LostFoundModel(
      id: map['id'] ?? '',
      item: map['item'] ?? '',
      location: map['location'] ?? '',
      status: map['status'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'item': item,
      'location': location,
      'status': status,
    };
  }
}