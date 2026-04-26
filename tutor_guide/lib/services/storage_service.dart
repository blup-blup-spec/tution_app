import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload a PDF file and return its download URL
  Future<String> uploadPDF(File file, String fileName) async {
    final ref = _storage.ref().child('lecture_notes/$fileName');
    final uploadTask = await ref.putFile(
      file,
      SettableMetadata(contentType: 'application/pdf'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  /// Delete a file from Storage by its download URL
  Future<void> deleteFile(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
    } catch (e) {
      // File might already be deleted; ignore
    }
  }
}
