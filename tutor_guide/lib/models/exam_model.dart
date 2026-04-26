import 'package:cloud_firestore/cloud_firestore.dart';

class Question {
  final String question;
  final List<String> options;
  final int correctAnswer; // index of correct option

  Question({
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  Map<String, dynamic> toMap() => {
    'question': question,
    'options': options,
    'correctAnswer': correctAnswer,
  };

  factory Question.fromMap(Map<String, dynamic> map) => Question(
    question: map['question'] ?? '',
    options: List<String>.from(map['options'] ?? []),
    correctAnswer: map['correctAnswer'] ?? 0,
  );
}

class ExamModel {
  final String id;
  final String title;
  final String subject;
  final String createdBy; // teacher UID
  final int duration; // minutes
  final int totalMarks;
  final List<Question> questions;
  final String status; // "upcoming", "live", "ended"
  final DateTime createdAt;

  ExamModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.createdBy,
    required this.duration,
    required this.totalMarks,
    required this.questions,
    this.status = 'upcoming',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'title': title,
    'subject': subject,
    'createdBy': createdBy,
    'duration': duration,
    'totalMarks': totalMarks,
    'questions': questions.map((q) => q.toMap()).toList(),
    'status': status,
    'createdAt': FieldValue.serverTimestamp(),
  };

  factory ExamModel.fromMap(Map<String, dynamic> map, String docId) {
    return ExamModel(
      id: docId,
      title: map['title'] ?? '',
      subject: map['subject'] ?? '',
      createdBy: map['createdBy'] ?? '',
      duration: map['duration'] ?? 30,
      totalMarks: map['totalMarks'] ?? 0,
      questions:
          (map['questions'] as List<dynamic>?)
              ?.map((q) => Question.fromMap(q as Map<String, dynamic>))
              .toList() ??
          [],
      status: map['status'] ?? 'upcoming',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
