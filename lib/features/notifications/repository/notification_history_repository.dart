import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';

/// One message the airport sent to passengers.
class NotificationHistoryEntry {
  const NotificationHistoryEntry({
    required this.id,
    required this.title,
    required this.body,
    this.destination,
    this.sentAt,
  });

  final String id;
  final String title;
  final String body;
  final String? destination;
  final DateTime? sentAt;

  factory NotificationHistoryEntry.fromMap(String id, Map<String, dynamic> map) {
    return NotificationHistoryEntry(
      id: id,
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      destination: map['destination'] as String?,
      sentAt: _asDate(map['sentAt'] ?? map['publishedAt'] ?? map['createdAt']),
    );
  }

  static DateTime? _asDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      final dynamic timestamp = value;
      final converted = timestamp.toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      return null;
    }
    return null;
  }
}

/// Reads the messages the trusted backend recorded after a send.
///
/// The list is the record of what the airport sent. It is not a delivery
/// receipt: a send request does not prove that a device showed the message.
abstract class NotificationHistoryRepository {
  Future<List<NotificationHistoryEntry>> recent({int limit = 30});
}

class FirestoreNotificationHistoryRepository
    implements NotificationHistoryRepository {
  FirestoreNotificationHistoryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<NotificationHistoryEntry>> recent({int limit = 30}) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.notifications)
          .orderBy('sentAt', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => NotificationHistoryEntry.fromMap(doc.id, doc.data()))
          .toList();
    } catch (error) {
      throw mapError(error);
    }
  }
}
