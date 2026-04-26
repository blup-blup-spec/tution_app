import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String title;
  final String subject;
  final String pdfUrl; // Firebase Storage URL
  final String uploadedBy; // teacher UID
  final DateTime date; // the date the note is for (calendar-wise)
  final DateTime createdAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.pdfUrl,
    required this.uploadedBy,
    required this.date,
    required this.createdAt,
  });

  factory NoteModel.fromMap(Map<String, dynamic> map, String id) {
    return NoteModel(
      id: id,
      title: map['title'] ?? '',
      subject: map['subject'] ?? '',
      pdfUrl: map['pdfUrl'] ?? '',
      uploadedBy: map['uploadedBy'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'pdfUrl': pdfUrl,
      'uploadedBy': uploadedBy,
      'date': Timestamp.fromDate(date),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
