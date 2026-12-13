import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/firebase_options.dart';

const String kFsHost = String.fromEnvironment('FS_HOST', defaultValue: '127.0.0.1');
const String kAuthHost = String.fromEnvironment('AUTH_HOST', defaultValue: '127.0.0.1');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
    FirebaseFirestore.instance.useFirestoreEmulator(kFsHost, 8088);
    FirebaseAuth.instance.useAuthEmulator(kAuthHost, 9098);
  });

  test('write and read a doc', () async {
    final auth = FirebaseAuth.instance;
    final cred = await auth.createUserWithEmailAndPassword(
      email: 'smoke@example.com',
      password: 'password123',
    );
    final uid = cred.user!.uid;

    final fs = FirebaseFirestore.instance;
    await fs.collection('smoke').doc(uid).set({'hello': 'world'});
    final snap = await fs.collection('smoke').doc(uid).get();
    expect(snap.data()?['hello'], 'world');
    await auth.signOut();
  });
}