class AirportGuideModel {
  final String id;
  final String title;
  final String description;
  final String icon;

  const AirportGuideModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  factory AirportGuideModel.fromMap(Map<String, dynamic> map) {
    return AirportGuideModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      icon: map['icon'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
    };
  }
}