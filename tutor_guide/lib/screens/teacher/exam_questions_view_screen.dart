import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../models/exam_model.dart';
import '../../widgets/app_theme.dart';

/// Teacher views ALL questions at once (document format) + can download as PDF
class ExamQuestionsViewScreen extends StatelessWidget {
  final ExamModel exam;
  const ExamQuestionsViewScreen({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          exam.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          // Download / Print as PDF
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: AppTheme.accent),
            tooltip: 'Download PDF',
            onPressed: () => _exportPdf(context),
          ),
          IconButton(
            icon: const Icon(Icons.print, color: AppTheme.primary),
            tooltip: 'Print',
            onPressed: () => _exportPdf(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── Exam Header ───
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primary.withValues(alpha: 0.12),
                  AppTheme.accent.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _infoPill(Icons.subject, exam.subject),
                    const SizedBox(width: 8),
                    _infoPill(Icons.timer, '${exam.duration} min'),
                    const SizedBox(width: 8),
                    _infoPill(Icons.quiz, '${exam.questions.length} Questions'),
                    const SizedBox(width: 8),
                    _infoPill(Icons.star, '${exam.totalMarks} Marks'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ─── All Questions (document format) ───
          ...List.generate(exam.questions.length, (i) {
            final q = exam.questions[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question number + text
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          q.question,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Options with correct answer highlighted
                  ...List.generate(q.options.length, (optIdx) {
                    final isCorrect = optIdx == q.correctAnswer;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? AppTheme.accent.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isCorrect ? AppTheme.accent : AppTheme.divider,
                          width: isCorrect ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCorrect
                                  ? AppTheme.accent
                                  : Colors.transparent,
                              border: Border.all(
                                color: isCorrect
                                    ? AppTheme.accent
                                    : AppTheme.textSecondary,
                              ),
                            ),
                            child: Center(
                              child: isCorrect
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : Text(
                                      String.fromCharCode(65 + optIdx),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              q.options[optIdx],
                              style: TextStyle(
                                color: isCorrect
                                    ? AppTheme.accent
                                    : AppTheme.textPrimary,
                                fontWeight: isCorrect
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (isCorrect)
                            const Text(
                              '✓ Correct',
                              style: TextStyle(
                                color: AppTheme.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _infoPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── PDF Export ───
  Future<void> _exportPdf(BuildContext context) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (pw.Context ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              exam.title,
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Subject: ${exam.subject}  |  Duration: ${exam.duration} min  |  Total Marks: ${exam.totalMarks}',
              style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
            ),
            pw.Divider(),
            pw.SizedBox(height: 8),
          ],
        ),
        build: (pw.Context ctx) {
          return exam.questions.asMap().entries.map((entry) {
            final i = entry.key;
            final q = entry.value;
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 16),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Q${i + 1}. ${q.question}',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  ...List.generate(q.options.length, (optIdx) {
                    final label = String.fromCharCode(65 + optIdx);
                    final isCorrect = optIdx == q.correctAnswer;
                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 3),
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: isCorrect
                          ? pw.BoxDecoration(
                              color: PdfColors.green50,
                              border: pw.Border.all(color: PdfColors.green),
                              borderRadius: pw.BorderRadius.circular(4),
                            )
                          : null,
                      child: pw.Text(
                        '$label. ${q.options[optIdx]}${isCorrect ? '  ✓' : ''}',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: isCorrect
                              ? pw.FontWeight.bold
                              : pw.FontWeight.normal,
                          color: isCorrect
                              ? PdfColors.green800
                              : PdfColors.black,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }).toList();
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: '${exam.title}_questions',
    );
  }
}
