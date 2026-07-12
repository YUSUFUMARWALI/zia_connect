class BookingModel {
  final String id;
  final String bookingType;
  final String title;
  final String reference;
  final DateTime bookingDate;
  final String status;

  const BookingModel({
    required this.id,
    required this.bookingType,
    required this.title,
    required this.reference,
    required this.bookingDate,
    required this.status,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] ?? '',
      bookingType: map['bookingType'] ?? '',
      title: map['title'] ?? '',
      reference: map['reference'] ?? '',
      bookingDate: DateTime.tryParse(
            map['bookingDate'] ?? '',
          ) ??
          DateTime.now(),
      status: map['status'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingType': bookingType,
      'title': title,
      'reference': reference,
      'bookingDate': bookingDate.toIso8601String(),
      'status': status,
    };
  }
}