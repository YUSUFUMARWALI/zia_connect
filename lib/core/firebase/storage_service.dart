import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  Reference reference(String path) {
    return _storage.ref(path);
  }

  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    String? contentType,
  }) async {
    final metadata = contentType == null
        ? null
        : SettableMetadata(contentType: contentType);

    final snapshot = await reference(path).putData(bytes, metadata);

    return snapshot.ref.getDownloadURL();
  }

  Future<void> delete(String path) async {
    await reference(path).delete();
  }

  Future<String> getDownloadUrl(String path) {
    return reference(path).getDownloadURL();
  }
}
