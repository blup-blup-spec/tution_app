import 'package:flutter/material.dart';
import '../../models/exam_model.dart';
import '../../models/exam_session_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';
import 'exam_questions_view_screen.dart';

/// Teacher views real-time exam results + tab switch counts
class ExamDashboardScreen extends StatelessWidget {
  final ExamModel exam;
  const ExamDashboardScreen({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          exam.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (status) {
              FirestoreService().updateExamStatus(exam.id, status);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Exam status → $status')));
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'upcoming',
                child: Text('Set Upcoming'),
              ),
              const PopupMenuItem(value: 'live', child: Text('Go Live 🟢')),
              const PopupMenuItem(value: 'ended', child: Text('End Exam 🔴')),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<ExamSessionModel>>(
        stream: FirestoreService().getExamSessions(exam.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final sessions = snapshot.data ?? [];

          return CustomScrollView(
            slivers: [
              // ─── Exam Info Header ───
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Row(
                    children: [
                      _infoPill(Icons.subject, exam.subject),
                      const SizedBox(width: 12),
                      _infoPill(Icons.timer, '${exam.duration} min'),
                      const SizedBox(width: 12),
                      _infoPill(Icons.quiz, '${exam.questions.length} Q'),
                      const Spacer(),
                      _statusBadge(exam.status),
                    ],
                  ),
                ),
              ),

              // ─── View Questions Button ───
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ExamQuestionsViewScreen(exam: exam),
                        ),
                      );
                    },
                    icon: const Icon(Icons.description, size: 18),
                    label: const Text('View All Questions & Download PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),

              // ─── Summary Dashboard ───
              if (sessions.isNotEmpty)
                SliverToBoxAdapter(child: _buildSummaryDashboard(sessions)),

              // ─── Section Header ───
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Student Results',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${sessions.length} student${sessions.length != 1 ? 's' : ''}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Student Cards or Empty ───
              if (sessions.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hourglass_empty,
                          size: 48,
                          color: AppTheme.textSecondary,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No students have started yet',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _buildSessionCard(context, sessions[index]),
                    childCount: sessions.length,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  // ─── Summary Dashboard ───
  Widget _buildSummaryDashboard(List<ExamSessionModel> sessions) {
    final submitted = sessions.where((s) => s.submitted).toList();
    final totalAttempted = sessions.length;
    final totalSubmitted = submitted.length;

    double avgScore = 0;
    int highScore = 0;
    int lowScore = exam.totalMarks;
    if (submitted.isNotEmpty) {
      final scores = submitted.map((s) => s.score).toList();
      avgScore = scores.reduce((a, b) => a + b) / scores.length;
      highScore = scores.reduce((a, b) => a > b ? a : b);
      lowScore = scores.reduce((a, b) => a < b ? a : b);
    }

    final totalTabSwitches = sessions.fold<int>(
      0,
      (sum, s) => sum + s.tabSwitchCount,
    );
    final studentsWhoLeft = sessions.where((s) => s.tabSwitchCount > 0).length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 Dashboard',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          // Row 1: Scores
          Row(
            children: [
              _statCard('Attempted', '$totalAttempted', AppTheme.primary),
              const SizedBox(width: 8),
              _statCard('Submitted', '$totalSubmitted', AppTheme.accent),
              const SizedBox(width: 8),
              _statCard(
                'Avg Score',
                avgScore.toStringAsFixed(1),
                AppTheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 2: High/Low + Tab switches
          Row(
            children: [
              _statCard(
                'Highest',
                '$highScore/${exam.totalMarks}',
                AppTheme.accent,
              ),
              const SizedBox(width: 8),
              _statCard(
                'Lowest',
                submitted.isEmpty ? '—' : '$lowScore/${exam.totalMarks}',
                AppTheme.error,
              ),
              const SizedBox(width: 8),
              _statCard('⚠ Left App', '$studentsWhoLeft', AppTheme.error),
            ],
          ),

          // Tab switch alert
          if (totalTabSwitches > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.error.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber,
                    color: AppTheme.error,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$studentsWhoLeft student${studentsWhoLeft != 1 ? 's' : ''} left the app ($totalTabSwitches total switches)',
                      style: const TextStyle(
                        color: AppTheme.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─── Per-Student Card ───
  Widget _buildSessionCard(BuildContext context, ExamSessionModel session) {
    final hasWarning = session.tabSwitchCount > 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      color: hasWarning
          ? AppTheme.error.withValues(alpha: 0.05)
          : AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasWarning
              ? AppTheme.error.withValues(alpha: 0.3)
              : AppTheme.divider,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: hasWarning
                      ? AppTheme.error.withValues(alpha: 0.15)
                      : AppTheme.accent.withValues(alpha: 0.15),
                  child: Text(
                    session.studentName.isNotEmpty
                        ? session.studentName[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      color: hasWarning ? AppTheme.error : AppTheme.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.studentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        session.submitted ? 'Submitted ✓' : 'In progress...',
                        style: TextStyle(
                          fontSize: 12,
                          color: session.submitted
                              ? AppTheme.accent
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      session.submitted
                          ? '${session.score}/${exam.totalMarks}'
                          : '—',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: session.submitted
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    const Text(
                      'Score',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (hasWarning) ...[
              const Divider(color: AppTheme.divider, height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber,
                    color: AppTheme.error,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '⚠ Left app ${session.tabSwitchCount} time${session.tabSwitchCount != 1 ? 's' : ''}',
                    style: const TextStyle(
                      color: AppTheme.error,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _showTabLog(context, session),
                    child: const Text(
                      'View Log',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showTabLog(BuildContext context, ExamSessionModel session) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${session.studentName} — Tab Switch Log',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (session.tabSwitchLog.isEmpty)
              const Text(
                'No events recorded',
                style: TextStyle(color: AppTheme.textSecondary),
              )
            else
              ...session.tabSwitchLog.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(
                        entry.action == 'left'
                            ? Icons.exit_to_app
                            : Icons.login,
                        color: entry.action == 'left'
                            ? AppTheme.error
                            : AppTheme.accent,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.action == 'left' ? 'Left app' : 'Returned',
                        style: TextStyle(
                          color: entry.action == 'left'
                              ? AppTheme.error
                              : AppTheme.accent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}:${entry.timestamp.second.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'live':
        color = AppTheme.accent;
        label = '● LIVE';
        break;
      case 'ended':
        color = AppTheme.error;
        label = '● ENDED';
        break;
      default:
        color = AppTheme.textSecondary;
        label = '● UPCOMING';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
