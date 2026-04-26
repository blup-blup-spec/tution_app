import 'package:cloud_firestore/cloud_firestore.dart';

class TabSwitchEntry {
  final DateTime timestamp;
  final String action; // "left" or "returned"

  TabSwitchEntry({required this.timestamp, required this.action});

  Map<String, dynamic> toMap() => {
    'timestamp': Timestamp.fromDate(timestamp),
    'action': action,
  };

  factory TabSwitchEntry.fromMap(Map<String, dynamic> map) => TabSwitchEntry(
    timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    action: map['action'] ?? '',
  );
}

class ExamSessionModel {
  final String id;
  final String examId;
  final String studentUid;
  final String studentName;
  final Map<int, int> answers; // questionIndex → selectedOptionIndex
  final int score;
  final int tabSwitchCount;
  final List<TabSwitchEntry> tabSwitchLog;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final bool submitted;

  ExamSessionModel({
    required this.id,
    required this.examId,
    required this.studentUid,
    required this.studentName,
    this.answers = const {},
    this.score = 0,
    this.tabSwitchCount = 0,
    this.tabSwitchLog = const [],
    DateTime? startedAt,
    this.submittedAt,
    this.submitted = false,
  }) : startedAt = startedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'examId': examId,
    'studentUid': studentUid,
    'studentName': studentName,
    'answers': answers.map((k, v) => MapEntry(k.toString(), v)),
    'score': score,
    'tabSwitchCount': tabSwitchCount,
    'tabSwitchLog': tabSwitchLog.map((e) => e.toMap()).toList(),
    'startedAt': Timestamp.fromDate(startedAt),
    'submittedAt': submittedAt != null
        ? Timestamp.fromDate(submittedAt!)
        : null,
    'submitted': submitted,
  };

  factory ExamSessionModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawAnswers = map['answers'] as Map<String, dynamic>? ?? {};
    return ExamSessionModel(
      id: docId,
      examId: map['examId'] ?? '',
      studentUid: map['studentUid'] ?? '',
      studentName: map['studentName'] ?? '',
      answers: rawAnswers.map((k, v) => MapEntry(int.parse(k), v as int)),
      score: map['score'] ?? 0,
      tabSwitchCount: map['tabSwitchCount'] ?? 0,
      tabSwitchLog:
          (map['tabSwitchLog'] as List<dynamic>?)
              ?.map((e) => TabSwitchEntry.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      startedAt: (map['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      submittedAt: (map['submittedAt'] as Timestamp?)?.toDate(),
      submitted: map['submitted'] ?? false,
    );
  }
}
