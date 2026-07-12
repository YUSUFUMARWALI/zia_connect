class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final String date;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.date,
  });

  factory AnnouncementModel.fromMap(Map<String, dynamic> map) {
    return AnnouncementModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      date: map['date'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'date': date,
    };
  }
}