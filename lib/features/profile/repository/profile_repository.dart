import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_collections.dart';
import '../models/profile_model.dart';

/// Reads and writes the private profile of one passenger.
abstract class ProfileRepository {
  Future<ProfileModel?> getProfile(String uid);

  Stream<ProfileModel?> watchProfile(String uid);

  /// Writes the profile only when it does not exist yet.
  ///
  /// Safe to call on every sign-in: it repairs a registration that failed
  /// after the Firebase account was created.
  Future<void> createProfileIfMissing({
    required String uid,
    required String email,
    required String fullName,
    required bool emailVerified,
  });

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
  });

  Future<void> deleteProfile(String uid);
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirebaseCollections.users);

  @override
  Future<ProfileModel?> getProfile(String uid) async {
    try {
      final doc = await _users.doc(uid).get();
      if (!doc.exists) return null;
      return ProfileModel.fromMap(doc.data()!);
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Stream<ProfileModel?> watchProfile(String uid) async* {
    try {
      await for (final doc in _users.doc(uid).snapshots()) {
        final data = doc.data();
        if (!doc.exists || data == null) {
          yield null;
          continue;
        }
        yield ProfileModel.fromMap(data);
      }
    } catch (error) {
      // Throwing inside handleError() does not reach the listener, so the
      // screen fell back to a generic message. An async* generator delivers
      // the mapped AppException to StreamBuilder instead.
      throw mapError(error);
    }
  }

  @override
  Future<void> createProfileIfMissing({
    required String uid,
    required String email,
    required String fullName,
    required bool emailVerified,
  }) async {
    try {
      final docRef = _users.doc(uid);
      final snapshot = await docRef.get();
      if (snapshot.exists) {
        final existing = ProfileModel.fromMap(snapshot.data() ?? const {});
        if (existing.fullName.isEmpty && fullName.isNotEmpty) {
          await docRef.update({'fullName': fullName});
        }
        return;
      }

      final profile = ProfileModel(
        uid: uid,
        fullName: fullName,
        email: email,
        phone: '',
        role: ProfileModel.passengerRole,
        photoUrl: '',
        emailVerified: emailVerified,
      );

      await docRef.set({
        ...profile.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
  }) async {
    try {
      await _users.doc(uid).update({
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> deleteProfile(String uid) async {
    try {
      await _users.doc(uid).delete();
    } catch (error) {
      debugPrint('Profile delete failed for $uid');
      throw mapError(error);
    }
  }
}
