/// A passenger profile stored in `users/{uid}`.
///
/// The role is always `passenger` for the mobile app. Administrator roles are
/// set only by trusted backend configuration, never by the client.
class ProfileModel {
  const ProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.photoUrl,
    required this.emailVerified,
    this.createdAt,
    this.updatedAt,
  });

  static const String passengerRole = 'passenger';

  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String? photoUrl;
  final bool emailVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPassenger => role == passengerRole;

  String get displayName {
    final name = fullName.trim();
    if (name.isNotEmpty) return name;
    final emailName = email.split('@').first;
    return emailName.isEmpty ? 'Passenger' : emailName;
  }

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      uid: (map['uid'] as String?) ?? '',
      fullName: (map['fullName'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      role: (map['role'] as String?) ?? passengerRole,
      photoUrl: map['photoUrl'] as String?,
      emailVerified: (map['emailVerified'] as bool?) ?? false,
      createdAt: _toDate(map['createdAt']),
      updatedAt: _toDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role,
      'photoUrl': photoUrl,
      'emailVerified': emailVerified,
    };
  }

  ProfileModel copyWith({
    String? fullName,
    String? phone,
    bool? emailVerified,
    String? role,
  }) {
    return ProfileModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      photoUrl: photoUrl,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Public fields only. Used for display, never for writes.
  Map<String, String> toDisplayMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
    };
  }

  static DateTime? _toDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    // Firestore Timestamp without importing cloud_firestore here.
    try {
      final dynamic timestamp = value;
      return timestamp.toDate() as DateTime;
    } catch (_) {
      return null;
    }
  }
}
