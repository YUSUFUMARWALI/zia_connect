class ProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String? photoUrl;
  final bool emailVerified;

  const ProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.photoUrl,
    required this.emailVerified,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'passenger',
      photoUrl: map['photoUrl'],
      emailVerified: map['emailVerified'] ?? false,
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
}
