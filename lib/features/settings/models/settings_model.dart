class SettingsModel {
  final String id;
  final String title;
  final String subtitle;
  final bool enabled;

  const SettingsModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.enabled,
  });

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      enabled: map['enabled'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'enabled': enabled,
    };
  }
}