import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'firebase_collections.dart';

/// Firebase Cloud Messaging support.
///
/// This service registers the device token for the signed-in passenger and
/// records which destination a notification tap asked for. It never sends a
/// notification: sending is a staff action in the trusted backend.
///
/// A tap sets [pendingDestination] once. The shell reads and clears it, so one
/// tap opens one screen.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  bool _initialised = false;

  /// Destination a tap asked for. Null when there is nothing to open.
  final ValueNotifier<String?> pendingDestination = ValueNotifier<String?>(
    null,
  );

  /// Last message that arrived while the app is open. The shell shows it and
  /// sets this back to null.
  final ValueNotifier<RemoteMessage?> foregroundMessage =
      ValueNotifier<RemoteMessage?>(null);

  /// Destination keys a notification may request.
  static const String destinationUpdates = 'updates';
  static const String destinationFlights = 'flights';
  static const String destinationRequests = 'requests';
  static const String destinationSupport = 'support';
  static const String destinationHome = 'home';

  static const Set<String> destinations = {
    destinationUpdates,
    destinationFlights,
    destinationRequests,
    destinationSupport,
    destinationHome,
  };

  Future<void> initialize() async {
    if (_initialised || kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;

      await messaging.requestPermission(alert: true, badge: true, sound: true);

      await _saveCurrentToken(messaging);

      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen((token) {
        _saveToken(token);
      });

      // A message shown while the app is open. Delivery itself is decided by
      // the system. The app only routes the tap.
      FirebaseMessaging.onMessage.listen((message) {
        foregroundMessage.value = message;
      });

      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          _saveCurrentToken(messaging);
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final destination = _destinationFor(message);
        if (destination != null) {
          pendingDestination.value = destination;
        }
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        pendingDestination.value = _destinationFor(initialMessage);
      }

      _initialised = true;
    } catch (error) {
      // Notifications are a convenience. A failure must never stop the app.
      debugPrint('Notification setup skipped (${error.runtimeType})');
    }
  }

  /// Reads and checks the requested destination. An unknown value is ignored.
  String? _destinationFor(RemoteMessage message) {
    final value = message.data['destination'];
    if (value is String && destinations.contains(value)) return value;
    return null;
  }

  Future<void> _saveCurrentToken(FirebaseMessaging messaging) async {
    try {
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) {
        await _saveToken(token);
      }
    } catch (error) {
      debugPrint('FCM token read failed (${error.runtimeType})');
    }
  }

  /// Stores the token under the signed-in passenger only.
  Future<void> _saveToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance
          .collection(FirebaseCollections.users)
          .doc(uid)
          .collection(FirebaseCollections.devices)
          .doc(token)
          .set({
            'token': token,
            'platform': defaultTargetPlatform.name,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (error) {
      debugPrint('FCM token save failed (${error.runtimeType})');
    }
  }

  /// Removes this device token and stops delivery to it.
  ///
  /// Call it while the passenger is still signed in, before sign-out, so the
  /// stored token belongs to the right account. A failure is logged: it must
  /// not block the sign-out.
  Future<void> removeToken() async {
    if (kIsWeb) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final messaging = FirebaseMessaging.instance;

    try {
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (uid != null && token != null) {
        await FirebaseFirestore.instance
            .collection(FirebaseCollections.users)
            .doc(uid)
            .collection(FirebaseCollections.devices)
            .doc(token)
            .delete();
      }
      // ignore: deprecated_member_use
      await messaging.deleteToken();
    } catch (error) {
      debugPrint('FCM token removal failed (${error.runtimeType})');
    }

    pendingDestination.value = null;
    foregroundMessage.value = null;
  }
}
