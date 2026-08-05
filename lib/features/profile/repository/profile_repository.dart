import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/profile_model.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createProfile({
    required User user,
    required String fullName,
  }) async {
    final profile = ProfileModel(
      uid: user.uid,
      fullName: fullName,
      email: user.email ?? '',
      phone: '',
      role: 'passenger',
      photoUrl: '',
      emailVerified: user.emailVerified,
    );

    await _firestore.collection('users').doc(user.uid).set(profile.toMap());
  }

  Future<ProfileModel?> getProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) {
      return null;
    }

    return ProfileModel.fromMap(doc.data()!);
  }
}
