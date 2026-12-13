import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/firebase_options.dart';

const String kFsHost = String.fromEnvironment('FS_HOST', defaultValue: '127.0.0.1');
const String kAuthHost = String.fromEnvironment('AUTH_HOST', defaultValue: '127.0.0.1');

Future<void> initEmulator() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  FirebaseFirestore.instance.useFirestoreEmulator(kFsHost, 8088);
  FirebaseAuth.instance.useAuthEmulator(kAuthHost, 9098);
}

// ignore: avoid_classes_with_only_static_members
class EmulatorAuth {
  static Future<String> signInOrCreate(String email, String password) async {
    final auth = FirebaseAuth.instance;
    try {
      await auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (_) {
      await auth.signInWithEmailAndPassword(email: email, password: password);
    }
    return auth.currentUser!.uid;
  }
}