import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/lecture_model.dart';
import '../models/exam_model.dart';
import '../models/exam_session_model.dart';
import '../models/task_model.dart';
import '../models/note_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── User Operations ───

  /// Create a user document in Firestore
  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  /// Get a single user by UID
  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _db.collection('users').get();
    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Get users by role
  Future<List<UserModel>> getUsersByRole(String role) async {
    final snapshot = await _db
        .collection('users')
        .where('role', isEqualTo: role)
        .get();
    return snapshot.docs
        .map((doc) => UserModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// Delete a user document from Firestore
  Future<void> deleteUser(String uid) async {
    await _db.collection('users').doc(uid).delete();
  }

  /// Approve a student (teacher action)
  Future<void> approveStudent(String uid) async {
    await _db.collection('users').doc(uid).update({
      'approved': true,
      'status': 'active',
    });
  }

  /// Remove/ban a student (teacher action)
  Future<void> removeStudent(String uid) async {
    await _db.collection('users').doc(uid).update({
      'approved': false,
      'status': 'removed',
    });
  }

  /// Reinstate a removed student
  Future<void> reinstateStudent(String uid) async {
    await _db.collection('users').doc(uid).update({
      'approved': true,
      'status': 'active',
    });
  }

  /// Real-time stream of students filtered by status (optimized for 100+)
  /// Each tab only loads the students it needs instead of ALL students
  Stream<List<UserModel>> getStudentsByStatus(String status) {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'student')
        .where('status', isEqualTo: status)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Stream of pending students (for badge counts etc.)
  Stream<List<UserModel>> getPendingStudentsStream() =>
      getStudentsByStatus('pending');

  /// Stream of active students
  Stream<List<UserModel>> getActiveStudentsStream() =>
      getStudentsByStatus('active');

  /// Stream of removed students
  Stream<List<UserModel>> getRemovedStudentsStream() =>
      getStudentsByStatus('removed');

  /// Fallback: Real-time stream of ALL students (only used if needed)
  Stream<List<UserModel>> getStudentsStream() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'student')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  // ─── Lecture Operations ───

  /// Add a new lecture
  Future<void> addLecture(LectureModel lecture) async {
    await _db.collection('lectures').add(lecture.toMap());
  }

  /// Get all lectures (ordered by creation date)
  Stream<List<LectureModel>> getLectures() {
    return _db
        .collection('lectures')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LectureModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Get lectures by a specific teacher
  Stream<List<LectureModel>> getLecturesByTeacher(String teacherUid) {
    return _db
        .collection('lectures')
        .where('uploadedBy', isEqualTo: teacherUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LectureModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Delete a lecture
  Future<void> deleteLecture(String lectureId) async {
    await _db.collection('lectures').doc(lectureId).delete();
  }

  // ─── Task Operations ───

  /// Create a new task
  Future<void> createTask(TaskModel task) async {
    await _db.collection('tasks').add(task.toMap());
  }

  /// Get all tasks (for students — ordered by due date)
  Stream<List<TaskModel>> getAllTasks() {
    return _db
        .collection('tasks')
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => TaskModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Get tasks by teacher
  Stream<List<TaskModel>> getTasksByTeacher(String teacherUid) {
    return _db
        .collection('tasks')
        .where('createdBy', isEqualTo: teacherUid)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => TaskModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    await _db.collection('tasks').doc(taskId).delete();
  }

  // ─── Notes Operations ───

  /// Upload a note
  Future<void> createNote(NoteModel note) async {
    await _db.collection('notes').add(note.toMap());
  }

  /// Get all notes (ordered by date descending)
  Stream<List<NoteModel>> getAllNotes() {
    return _db
        .collection('notes')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => NoteModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Get notes by teacher
  Stream<List<NoteModel>> getNotesByTeacher(String teacherUid) {
    return _db
        .collection('notes')
        .where('uploadedBy', isEqualTo: teacherUid)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => NoteModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Delete a note
  Future<void> deleteNote(String noteId) async {
    await _db.collection('notes').doc(noteId).delete();
  }

  // ─── Exam Operations ───

  /// Create a new exam
  Future<String> createExam(ExamModel exam) async {
    final doc = await _db.collection('exams').add(exam.toMap());
    return doc.id;
  }

  /// Update exam status (upcoming → live → ended)
  Future<void> updateExamStatus(String examId, String status) async {
    await _db.collection('exams').doc(examId).update({'status': status});
  }

  /// Get all exams
  Stream<List<ExamModel>> getAllExams() {
    return _db
        .collection('exams')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => ExamModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Get exams by teacher
  Stream<List<ExamModel>> getExamsByTeacher(String teacherUid) {
    return _db
        .collection('exams')
        .where('createdBy', isEqualTo: teacherUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => ExamModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Get active exams (live status)
  Stream<List<ExamModel>> getActiveExams() {
    return _db
        .collection('exams')
        .where('status', isEqualTo: 'live')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => ExamModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  /// Delete an exam and all its sessions
  Future<void> deleteExam(String examId) async {
    final sessions = await _db
        .collection('exam_sessions')
        .where('examId', isEqualTo: examId)
        .get();
    for (var doc in sessions.docs) {
      await doc.reference.delete();
    }
    await _db.collection('exams').doc(examId).delete();
  }

  // ─── Exam Session Operations ───

  /// Create an exam session (student starts exam)
  Future<String> createExamSession(ExamSessionModel session) async {
    final doc = await _db.collection('exam_sessions').add(session.toMap());
    return doc.id;
  }

  /// Get session for a student in a specific exam
  Future<ExamSessionModel?> getStudentSession(
    String examId,
    String studentUid,
  ) async {
    final snap = await _db
        .collection('exam_sessions')
        .where('examId', isEqualTo: examId)
        .where('studentUid', isEqualTo: studentUid)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return ExamSessionModel.fromMap(snap.docs.first.data(), snap.docs.first.id);
  }

  /// Get all sessions for an exam (teacher view)
  Stream<List<ExamSessionModel>> getExamSessions(String examId) {
    return _db
        .collection('exam_sessions')
        .where('examId', isEqualTo: examId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => ExamSessionModel.fromMap(d.data(), d.id))
              .toList(),
        );
  }

  /// Record a tab switch (student left or returned to app)
  Future<void> recordTabSwitch(String sessionId, String action) async {
    await _db.collection('exam_sessions').doc(sessionId).update({
      'tabSwitchCount': FieldValue.increment(1),
      'tabSwitchLog': FieldValue.arrayUnion([
        {'timestamp': Timestamp.now(), 'action': action},
      ]),
    });
  }

  /// Update student answers
  Future<void> updateAnswers(String sessionId, Map<int, int> answers) async {
    await _db.collection('exam_sessions').doc(sessionId).update({
      'answers': answers.map((k, v) => MapEntry(k.toString(), v)),
    });
  }

  /// Submit exam (calculate score and mark as submitted)
  Future<void> submitExam(String sessionId, int score) async {
    await _db.collection('exam_sessions').doc(sessionId).update({
      'score': score,
      'submitted': true,
      'submittedAt': FieldValue.serverTimestamp(),
    });
  }
}
