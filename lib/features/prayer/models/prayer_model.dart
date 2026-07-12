class PrayerModel {
  final String id;
  final String name;
  final String time;

  const PrayerModel({
    required this.id,
    required this.name,
    required this.time,
  });

  factory PrayerModel.fromMap(Map<String, dynamic> map) {
    return PrayerModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      time: map['time'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'time': time,
    };
  }
}