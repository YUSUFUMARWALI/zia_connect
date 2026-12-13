import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'emulator_setup.dart';
import '../lib/core/firebase/firebase_collections.dart';
import '../lib/features/support/models/support_request_model.dart';
import '../lib/features/support/repository/support_request_repository.dart';

void main() {
  setUpAll(() async {
    await initEmulator();
  });

  test('passenger submits a request and reads own history', () async {
    final uid = await EmulatorAuth.signInOrCreate('passenger1@test.com', 'pass1234');
    final repo = FirestoreSupportRequestRepository();
    final ref = generateSupportReference();
    await repo.submit(
      uid: uid,
      reference: ref,
      category: SupportCategory.baggage,
      subject: 'Lost baggage claim',
      description: 'My bag did not arrive on flight ZA123 yesterday.',
      contactPhone: '08012345678',
    );

    final snap = await FirebaseFirestore.instance
        .collection(FirebaseCollections.supportRequests)
        .doc(ref)
        .get();
    expect(snap.exists, isTrue);
    expect(snap.data()?['ownerUid'], uid);
    expect(snap.data()?['status'], 'submitted');

    final history = await repo.watchMine(uid).first;
    expect(history.any((r) => r.id == ref), isTrue);
  });

  test('a second passenger cannot read the first passenger request', () async {
    final uid1 = await EmulatorAuth.signInOrCreate('passenger2a@test.com', 'pass1234');
    final repo = FirestoreSupportRequestRepository();
    final ref = generateSupportReference();
    await repo.submit(
      uid: uid1,
      reference: ref,
      category: SupportCategory.flight,
      subject: 'Flight delay question',
      description: 'Please explain the delay on yesterday flight.',
      contactPhone: '08011111111',
    );

    final uid2 = await EmulatorAuth.signInOrCreate('passenger2b@test.com', 'pass1234');
    // Direct read of another user's document must fail under the rules.
    expect(
      () async => await FirebaseFirestore.instance
          .collection(FirebaseCollections.supportRequests)
          .doc(ref)
          .get(),
      throwsA(anything),
    );
    // Silence unused variable warning.
    expect(uid2, isNotNull);
  });

  test('ownership is stored as ownerUid and rules reject status change by passenger', () async {
    final uid = await EmulatorAuth.signInOrCreate('passenger3@test.com', 'pass1234');
    final repo = FirestoreSupportRequestRepository();
    final ref = generateSupportReference();
    await repo.submit(
      uid: uid,
      reference: ref,
      category: SupportCategory.terminal,
      subject: 'Terminal signage unclear',
      description: 'The signs to gate 12 are confusing for new travellers.',
      contactPhone: '08022222222',
    );

    // Passenger attempting to update status must be denied.
    expect(
      () async => await FirebaseFirestore.instance
          .collection(FirebaseCollections.supportRequests)
          .doc(ref)
          .update({'status': 'resolved', 'updatedAt': FieldValue.serverTimestamp()}),
      throwsA(anything),
    );
  });
}