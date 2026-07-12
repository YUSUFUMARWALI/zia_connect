class SupportModel {
  final String id;
  final String title;
  final String subtitle;
  final String icon;

  const SupportModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  factory SupportModel.fromMap(Map<String, dynamic> map) {
    return SupportModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      icon: map['icon'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'icon': icon,
    };
  }
}