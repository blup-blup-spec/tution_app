import 'dart:async';
import 'package:flutter/material.dart';
import 'package:no_screenshot/no_screenshot.dart';
import '../../models/exam_model.dart';
import '../../models/exam_session_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';

/// Student takes an exam — tracks tab switches via WidgetsBindingObserver
class TakeExamScreen extends StatefulWidget {
  final ExamModel exam;
  final String studentUid;
  final String studentName;

  const TakeExamScreen({
    super.key,
    required this.exam,
    required this.studentUid,
    required this.studentName,
  });

  @override
  State<TakeExamScreen> createState() => _TakeExamScreenState();
}

class _TakeExamScreenState extends State<TakeExamScreen>
    with WidgetsBindingObserver {
  final FirestoreService _db = FirestoreService();
  final NoScreenshot _noScreenshot = NoScreenshot.instance;
  String? _sessionId;
  Map<int, int> _answers = {};
  int _currentQuestion = 0;
  late int _remainingSeconds;
  Timer? _timer;
  bool _submitted = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _noScreenshot.screenshotOff(); // Block screenshots & recording
    _remainingSeconds = widget.exam.duration * 60;
    _startExam();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _noScreenshot.screenshotOn(); // Re-enable screenshots when leaving exam
    super.dispose();
  }

  Future<void> _startExam() async {
    // Check if session already exists
    final existing = await _db.getStudentSession(
      widget.exam.id,
      widget.studentUid,
    );

    if (existing != null) {
      if (existing.submitted) {
        setState(() {
          _submitted = true;
          _isLoading = false;
        });
        return;
      }
      _sessionId = existing.id;
      _answers = Map.from(existing.answers);
    } else {
      final session = ExamSessionModel(
        id: '',
        examId: widget.exam.id,
        studentUid: widget.studentUid,
        studentName: widget.studentName,
      );
      _sessionId = await _db.createExamSession(session);
    }

    setState(() => _isLoading = false);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _submitExam();
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  // ─── Tab Switch Detection ───
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_sessionId == null || _submitted) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // Student left the app!
      _db.recordTabSwitch(_sessionId!, 'left');
    } else if (state == AppLifecycleState.resumed) {
      // Student returned
      _db.recordTabSwitch(_sessionId!, 'returned');
    }
  }

  void _selectAnswer(int questionIndex, int optionIndex) {
    setState(() {
      _answers[questionIndex] = optionIndex;
    });
    // Save to Firestore in background
    _db.updateAnswers(_sessionId!, _answers);
  }

  int _calculateScore() {
    int score = 0;
    for (int i = 0; i < widget.exam.questions.length; i++) {
      if (_answers[i] == widget.exam.questions[i].correctAnswer) {
        score++;
      }
    }
    return score;
  }

  Future<void> _submitExam() async {
    if (_submitted || _sessionId == null) return;

    final score = _calculateScore();
    await _db.submitExam(_sessionId!, score);

    _timer?.cancel();
    setState(() => _submitted = true);

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text('Exam Submitted! 🎉'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score / ${widget.exam.totalMarks}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _getScoreMessage(score, widget.exam.totalMarks),
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    }
  }

  String _getScoreMessage(int score, int total) {
    final percentage = (score / total) * 100;
    if (percentage >= 80) return 'Excellent work!';
    if (percentage >= 60) return 'Good job!';
    if (percentage >= 40) return 'Keep practicing!';
    return 'Study harder next time!';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_submitted) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.exam.title)),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: AppTheme.accent, size: 64),
              SizedBox(height: 16),
              Text(
                'Exam Already Submitted',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final question = widget.exam.questions[_currentQuestion];
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final isLowTime = _remainingSeconds < 60;

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(widget.exam.title),
          actions: [
            // Timer
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isLowTime
                    ? AppTheme.error.withOpacity(0.2)
                    : AppTheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.timer,
                    size: 16,
                    color: isLowTime ? AppTheme.error : AppTheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isLowTime ? AppTheme.error : AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: SelectionContainer.disabled(
          child: Column(
            children: [
              // Security banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                color: AppTheme.error.withValues(alpha: 0.1),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shield, size: 12, color: AppTheme.error),
                    SizedBox(width: 4),
                    Text(
                      'Secure Mode • No screenshots • No copy',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Progress bar
              LinearProgressIndicator(
                value: (_currentQuestion + 1) / widget.exam.questions.length,
                backgroundColor: AppTheme.divider,
                valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question number
                      Text(
                        'Question ${_currentQuestion + 1} of ${widget.exam.questions.length}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Question text
                      Text(
                        question.question,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Options
                      ...List.generate(question.options.length, (i) {
                        final isSelected = _answers[_currentQuestion] == i;
                        return GestureDetector(
                          onTap: () => _selectAnswer(_currentQuestion, i),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primary.withOpacity(0.15)
                                  : AppTheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primary
                                    : AppTheme.divider,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? AppTheme.primary
                                        : AppTheme.surface,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppTheme.primary
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : Center(
                                          child: Text(
                                            String.fromCharCode(
                                              65 + i,
                                            ), // A, B, C, D
                                            style: const TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    question.options[i],
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppTheme.primary
                                          : AppTheme.textPrimary,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              // Navigation buttons
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  border: Border(top: BorderSide(color: AppTheme.divider)),
                ),
                child: Row(
                  children: [
                    if (_currentQuestion > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() => _currentQuestion--);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.primary),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Previous'),
                        ),
                      ),
                    if (_currentQuestion > 0) const SizedBox(width: 12),
                    Expanded(
                      child: _currentQuestion < widget.exam.questions.length - 1
                          ? ElevatedButton(
                              onPressed: () {
                                setState(() => _currentQuestion++);
                              },
                              child: const Text('Next'),
                            )
                          : ElevatedButton(
                              onPressed: _submitExam,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.accent,
                              ),
                              child: const Text('Submit Exam'),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
