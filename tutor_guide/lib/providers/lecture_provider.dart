import 'dart:io';
import 'package:flutter/material.dart';
import '../models/lecture_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class LectureProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Stream of all lectures
  Stream<List<LectureModel>> getAllLectures() {
    return _firestoreService.getLectures();
  }

  /// Stream of lectures by a specific teacher
  Stream<List<LectureModel>> getTeacherLectures(String teacherUid) {
    return _firestoreService.getLecturesByTeacher(teacherUid);
  }

  /// Upload a lecture (YouTube link + optional PDF)
  Future<bool> uploadLecture({
    required String title,
    required String subject,
    required String youtubeUrl,
    required String uploadedBy,
    File? pdfFile,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      // Extract YouTube video ID
      final videoId = LectureModel.extractVideoId(youtubeUrl);
      if (videoId == null) {
        _error = 'Invalid YouTube URL. Please enter a valid YouTube link.';
        _setLoading(false);
        return false;
      }

      // Upload PDF if provided
      String notesURL = '';
      if (pdfFile != null) {
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${pdfFile.path.split('/').last.split('\\').last}';
        notesURL = await _storageService.uploadPDF(pdfFile, fileName);
      }

      // Create lecture
      final lecture = LectureModel(
        id: '',
        title: title,
        subject: subject,
        youtubeVideoId: videoId,
        notesURL: notesURL,
        uploadedBy: uploadedBy,
        createdAt: DateTime.now(),
      );

      await _firestoreService.addLecture(lecture);
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Delete a lecture (admin only) — also clean up PDF from Storage
  Future<bool> deleteLecture(LectureModel lecture) async {
    _setLoading(true);
    _error = null;

    try {
      // Delete PDF from storage if exists
      if (lecture.notesURL.isNotEmpty) {
        await _storageService.deleteFile(lecture.notesURL);
      }

      // Delete lecture doc
      await _firestoreService.deleteLecture(lecture.id);
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
