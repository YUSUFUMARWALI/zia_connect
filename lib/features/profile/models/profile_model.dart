class ProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String nationality;
  final String profileImage;
  final bool isVerified;

  const ProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.nationality,
    required this.profileImage,
    required this.isVerified,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      nationality: map['nationality'] ?? '',
      profileImage: map['profileImage'] ?? '',
      isVerified: map['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'nationality': nationality,
      'profileImage': profileImage,
      'isVerified': isVerified,
    };
  }
}