import 'package:cloud_firestore/cloud_firestore.dart';

class LectureModel {
  final String id;
  final String title;
  final String subject;
  final String youtubeVideoId;
  final String notesURL;
  final String uploadedBy;
  final DateTime createdAt;

  LectureModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.youtubeVideoId,
    required this.notesURL,
    required this.uploadedBy,
    required this.createdAt,
  });

  factory LectureModel.fromMap(Map<String, dynamic> map, String id) {
    return LectureModel(
      id: id,
      title: map['title'] ?? '',
      subject: map['subject'] ?? '',
      youtubeVideoId: map['youtubeVideoId'] ?? '',
      notesURL: map['notesURL'] ?? '',
      uploadedBy: map['uploadedBy'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'youtubeVideoId': youtubeVideoId,
      'notesURL': notesURL,
      'uploadedBy': uploadedBy,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Extracts YouTube video ID from various URL formats:
  /// - https://www.youtube.com/watch?v=VIDEO_ID
  /// - https://youtu.be/VIDEO_ID
  /// - https://www.youtube.com/embed/VIDEO_ID
  /// - Just the VIDEO_ID itself
  static String? extractVideoId(String url) {
    url = url.trim();

    // Already a plain video ID (11 chars, alphanumeric + _ -)
    final plainIdRegex = RegExp(r'^[a-zA-Z0-9_-]{11}$');
    if (plainIdRegex.hasMatch(url)) return url;

    // Standard YouTube URL
    final standardRegex = RegExp(
      r'(?:youtube\.com\/(?:watch\?v=|embed\/|v\/|shorts\/)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
    );
    final match = standardRegex.firstMatch(url);
    if (match != null) return match.group(1);

    // Try query parameter
    final uri = Uri.tryParse(url);
    if (uri != null && uri.queryParameters.containsKey('v')) {
      final v = uri.queryParameters['v']!;
      if (v.length == 11) return v;
    }

    return null;
  }
}
