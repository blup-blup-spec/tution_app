import 'package:flutter/material.dart';
import '../../models/exam_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';

class CreateExamScreen extends StatefulWidget {
  final String teacherUid;
  const CreateExamScreen({super.key, required this.teacherUid});

  @override
  State<CreateExamScreen> createState() => _CreateExamScreenState();
}

class _CreateExamScreenState extends State<CreateExamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _durationCtrl = TextEditingController(text: '30');
  final List<_QuestionForm> _questions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _addQuestion(); // start with one question
  }

  void _addQuestion() {
    setState(() {
      _questions.add(_QuestionForm());
    });
  }

  void _removeQuestion(int index) {
    if (_questions.length > 1) {
      setState(() => _questions.removeAt(index));
    }
  }

  // ─── TEXT IMPORT (Smart Parser) ───

  void _showImportDialog() {
    final importCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text(
          'Import Questions from Text',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Just paste your questions!\n\n'
                  'Example:\n'
                  'What is the capital of India?\n'
                  'A) Mumbai\n'
                  'B) New Delhi\n'
                  'C) Kolkata\n'
                  'D) Chennai\n\n'
                  'Works with A) A: A. or a) formats',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: TextFormField(
                  controller: importCtrl,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Paste your questions here...',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.all(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = _parseQuestions(importCtrl.text);
              if (parsed.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Could not detect questions. Make sure options start with A/B/C/D.',
                    ),
                    backgroundColor: AppTheme.error,
                  ),
                );
                return;
              }
              Navigator.pop(ctx);
              // Step 2: Ask teacher to select correct answers
              _showAnswerSelectionDialog(parsed);
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  /// Step 2: Teacher selects correct answers for each imported question
  void _showAnswerSelectionDialog(List<_QuestionForm> parsed) {
    final selectedAnswers = List<int>.filled(parsed.length, -1);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppTheme.accent,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'Select Answers (${parsed.length} Qs)',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: ListView.builder(
              itemCount: parsed.length,
              itemBuilder: (context, qIdx) {
                final q = parsed[qIdx];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selectedAnswers[qIdx] >= 0
                          ? AppTheme.accent.withValues(alpha: 0.5)
                          : AppTheme.divider,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${qIdx + 1}. ${q.questionCtrl.text}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(4, (optIdx) {
                        if (q.optionCtrls[optIdx].text.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final isSelected = selectedAnswers[qIdx] == optIdx;
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedAnswers[qIdx] = optIdx;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.accent.withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.accent
                                    : AppTheme.divider,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? AppTheme.accent
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppTheme.accent
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          size: 12,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${String.fromCharCode(65 + optIdx)}) ${q.optionCtrls[optIdx].text}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected
                                          ? AppTheme.accent
                                          : AppTheme.textPrimary,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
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
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final unanswered = selectedAnswers.where((a) => a < 0).length;
                if (unanswered > 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$unanswered question(s) still need an answer!',
                      ),
                      backgroundColor: Colors.amber,
                    ),
                  );
                  return;
                }

                for (int i = 0; i < parsed.length; i++) {
                  parsed[i].correctAnswer = selectedAnswers[i];
                }
                setState(() {
                  _questions.clear();
                  _questions.addAll(parsed);
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Imported ${parsed.length} questions with answers! ✓',
                    ),
                    backgroundColor: AppTheme.accent,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accent),
              child: const Text(
                'Confirm Answers',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Smart parser — detects questions and options from ANY common MCQ format.
  ///
  /// Handles:
  ///   - Paragraphs + questions (multi-line text before options)
  ///   - Plain question followed by A) B) C) D)
  ///   - Options with A: A) A. a) separators
  ///   - Q: or Q1: or 1. or 1) prefixed questions
  ///   - Multiple questions back-to-back
  List<_QuestionForm> _parseQuestions(String text) {
    final result = <_QuestionForm>[];
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) return result;

    // Regex: option line starts with A-D (or a-d) followed by ) : . or space
    final optionRegex = RegExp(r'^([A-Da-d])\s*[):.]\s*(.+)');

    // Regex: strip question prefix like Q:, Q1:, 1., 1), Q1), etc.
    final questionPrefixRegex = RegExp(
      r'^(?:Q\s*\d*\s*[):.]\s*|\d+\s*[):.]\s*)?(.+)',
      caseSensitive: false,
    );

    // Accumulate text lines (paragraphs + question) and options separately
    List<String> textLines = [];
    List<String> currentOptions = [];

    void flushQuestion() {
      if (textLines.isNotEmpty && currentOptions.length >= 2) {
        final form = _QuestionForm();
        // Join all accumulated text lines into one question/paragraph
        form.questionCtrl.text = textLines.join('\n');
        for (int i = 0; i < currentOptions.length && i < 4; i++) {
          form.optionCtrls[i].text = currentOptions[i];
        }
        form.correctAnswer = -1;
        result.add(form);
      }
      textLines = [];
      currentOptions = [];
    }

    for (final line in lines) {
      final optionMatch = optionRegex.firstMatch(line);

      if (optionMatch != null) {
        // This line is an option (A/B/C/D)
        // Check if this is option A starting a new set after previous options
        final optionLetter = optionMatch.group(1)!.toUpperCase();
        if (optionLetter == 'A' && currentOptions.isNotEmpty) {
          // New question is starting — flush the previous one
          flushQuestion();
        }
        final optionText = optionMatch.group(2)!.trim();
        currentOptions.add(optionText);
      } else {
        // Non-option line — could be paragraph text or question text
        if (currentOptions.isNotEmpty) {
          // We had options before, so this is a NEW question starting
          flushQuestion();
        }
        // Strip any question prefix (Q1:, 1., etc.) and accumulate
        final qMatch = questionPrefixRegex.firstMatch(line);
        textLines.add(qMatch?.group(1)?.trim() ?? line);
      }
    }

    // Don't forget the last question
    flushQuestion();

    return result;
  }

  Future<void> _createExam() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate all questions have correct answers selected
    for (int i = 0; i < _questions.length; i++) {
      if (_questions[i].correctAnswer < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Select correct answer for Q${i + 1}')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final questions = _questions
          .map(
            (q) => Question(
              question: q.questionCtrl.text.trim(),
              options: q.optionCtrls.map((c) => c.text.trim()).toList(),
              correctAnswer: q.correctAnswer,
            ),
          )
          .toList();

      final exam = ExamModel(
        id: '',
        title: _titleCtrl.text.trim(),
        subject: _subjectCtrl.text.trim(),
        createdBy: widget.teacherUid,
        duration: int.tryParse(_durationCtrl.text) ?? 30,
        totalMarks: questions.length,
        questions: questions,
        status: 'upcoming',
      );

      await FirestoreService().createExam(exam);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exam created successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subjectCtrl.dispose();
    _durationCtrl.dispose();
    for (var q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Exam',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Exam Title',
                prefixIcon: Icon(Icons.quiz_outlined),
              ),
              validator: (v) =>
                  v?.trim().isEmpty == true ? 'Enter title' : null,
            ),
            const SizedBox(height: 12),

            // Subject
            TextFormField(
              controller: _subjectCtrl,
              decoration: const InputDecoration(
                labelText: 'Subject',
                prefixIcon: Icon(Icons.subject),
              ),
              validator: (v) =>
                  v?.trim().isEmpty == true ? 'Enter subject' : null,
            ),
            const SizedBox(height: 12),

            // Duration
            TextFormField(
              controller: _durationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
                prefixIcon: Icon(Icons.timer_outlined),
              ),
              validator: (v) {
                if (v?.trim().isEmpty == true) return 'Enter duration';
                if (int.tryParse(v!) == null) return 'Enter a number';
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Questions header + Import button
            Row(
              children: [
                Text(
                  'Questions (${_questions.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                // ── Import from Text button ──
                TextButton.icon(
                  onPressed: _showImportDialog,
                  icon: const Icon(Icons.text_snippet_outlined, size: 18),
                  label: const Text('Import Text'),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.accent),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: _addQuestion,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Question cards
            ...List.generate(_questions.length, (i) {
              return _buildQuestionCard(i);
            }),

            const SizedBox(height: 24),

            // Submit
            ElevatedButton(
              onPressed: _isLoading ? null : _createExam,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Create Exam'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int index) {
    final q = _questions[index];
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Q${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    fontSize: 16,
                  ),
                ),
                if (_questions.length > 1)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppTheme.error,
                      size: 20,
                    ),
                    onPressed: () => _removeQuestion(index),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: q.questionCtrl,
              decoration: const InputDecoration(
                hintText: 'Enter question',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              validator: (v) =>
                  v?.trim().isEmpty == true ? 'Enter question' : null,
            ),
            const SizedBox(height: 12),

            // 4 options with radio selection
            ...List.generate(4, (optIndex) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() => q.correctAnswer = optIndex);
                      },
                      child: Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: q.correctAnswer == optIndex
                                ? AppTheme.accent
                                : AppTheme.textSecondary,
                            width: 2,
                          ),
                          color: q.correctAnswer == optIndex
                              ? AppTheme.accent
                              : Colors.transparent,
                        ),
                        child: q.correctAnswer == optIndex
                            ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: q.optionCtrls[optIndex],
                        decoration: InputDecoration(
                          hintText: 'Option ${optIndex + 1}',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            v?.trim().isEmpty == true ? 'Enter option' : null,
                      ),
                    ),
                  ],
                ),
              );
            }),

            if (q.correctAnswer >= 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '✓ Correct: Option ${q.correctAnswer + 1}',
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Helper class to hold form state for each question
class _QuestionForm {
  final TextEditingController questionCtrl = TextEditingController();
  final List<TextEditingController> optionCtrls = List.generate(
    4,
    (_) => TextEditingController(),
  );
  int correctAnswer = -1;

  void dispose() {
    questionCtrl.dispose();
    for (var c in optionCtrls) {
      c.dispose();
    }
  }
}
