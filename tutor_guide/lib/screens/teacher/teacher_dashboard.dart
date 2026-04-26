import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../providers/lecture_provider.dart';
import '../../models/lecture_model.dart';
import '../../models/user_model.dart';
import '../../models/task_model.dart';
import '../../models/note_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/lecture_card.dart';
import '../student/lecture_detail_screen.dart';
import 'upload_lecture_screen.dart';
import 'create_exam_screen.dart';
import 'create_task_screen.dart';
import 'upload_note_screen.dart';
import 'exam_dashboard_screen.dart';
import '../shared/profile_screen.dart';
import '../../models/exam_model.dart';

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.userModel;

    final titles = ['Lectures', 'Students', 'Tasks', 'Notes', 'Exams'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_currentIndex],
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: AppTheme.accent.withValues(alpha: 0.15),
            child: Text(
              user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'T',
              style: const TextStyle(
                color: AppTheme.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildLecturesTab(user),
          _buildStudentsTab(),
          _buildTasksTab(user),
          _buildNotesTab(user),
          _buildExamsTab(user),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library_outlined),
            activeIcon: Icon(Icons.video_library),
            label: 'Lectures',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outlined),
            activeIcon: Icon(Icons.people),
            label: 'Students',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_outlined),
            activeIcon: Icon(Icons.task),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.note_outlined),
            activeIcon: Icon(Icons.note),
            label: 'Notes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz_outlined),
            activeIcon: Icon(Icons.quiz),
            label: 'Exams',
          ),
        ],
      ),
      floatingActionButton: _buildFAB(user),
    );
  }

  Widget? _buildFAB(UserModel? user) {
    switch (_currentIndex) {
      case 0: // Lectures
        return FloatingActionButton.extended(
          heroTag: 'fab_lecture',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UploadLectureScreen()),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Upload'),
        );
      case 2: // Tasks
        return FloatingActionButton.extended(
          heroTag: 'fab_task',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CreateTaskScreen(teacherUid: user?.uid ?? ''),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('New Task'),
        );
      case 3: // Notes
        return FloatingActionButton.extended(
          heroTag: 'fab_note',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => UploadNoteScreen(teacherUid: user?.uid ?? ''),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Upload Note'),
        );
      case 4: // Exams
        return FloatingActionButton.extended(
          heroTag: 'fab_exam',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CreateExamScreen(teacherUid: user?.uid ?? ''),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Create Exam'),
        );
      default:
        return null;
    }
  }

  // ─── Tab 1: Lectures ───
  Widget _buildLecturesTab(UserModel? user) {
    final lectureProvider = context.read<LectureProvider>();

    return StreamBuilder<List<LectureModel>>(
      stream: lectureProvider.getAllLectures(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final lectures = snapshot.data ?? [];

        if (lectures.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.video_library_outlined,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 16),
                Text(
                  'No lectures uploaded yet',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap + to upload your first lecture',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: lectures.length,
          itemBuilder: (context, index) {
            return LectureCard(
              lecture: lectures[index],
              showDelete: true,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        LectureDetailScreen(lecture: lectures[index]),
                  ),
                );
              },
              onDelete: () => _confirmDelete(
                context,
                'Delete Lecture',
                'Are you sure you want to delete "${lectures[index].title}"?',
                () => context.read<LectureProvider>().deleteLecture(
                  lectures[index],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ─── Tab 2: Students (3 panels: Pending, Active, Removed) ───
  Widget _buildStudentsTab() {
    final svc = FirestoreService();
    // Use 3 separate streams — each only loads its own status group
    return StreamBuilder<List<UserModel>>(
      stream: svc.getPendingStudentsStream(),
      builder: (context, pendingSnap) {
        return StreamBuilder<List<UserModel>>(
          stream: svc.getActiveStudentsStream(),
          builder: (context, activeSnap) {
            return StreamBuilder<List<UserModel>>(
              stream: svc.getRemovedStudentsStream(),
              builder: (context, removedSnap) {
                final pending = pendingSnap.data ?? [];
                final active = activeSnap.data ?? [];
                final removed = removedSnap.data ?? [];
                final isLoading =
                    pendingSnap.connectionState == ConnectionState.waiting &&
                    activeSnap.connectionState == ConnectionState.waiting;

                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Stats header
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
                      child: Row(
                        children: [
                          _statPill(
                            '${pending.length}',
                            'Pending',
                            Colors.amber,
                          ),
                          const SizedBox(width: 10),
                          _statPill(
                            '${active.length}',
                            'Active',
                            AppTheme.accent,
                          ),
                          const SizedBox(width: 10),
                          _statPill(
                            '${removed.length}',
                            'Removed',
                            AppTheme.error,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ─── Class-wise Dashboard ───
                    _buildClassWiseDashboard(pending, active, removed),
                    const SizedBox(height: 16),

                    // ─── Section 1: Pending Requests ───
                    _sectionHeader(
                      '🔔 Pending Requests',
                      pending.length,
                      Colors.amber,
                    ),
                    if (pending.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No pending requests',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    else
                      ...pending.map(
                        (s) => _studentCard(s, _StudentCardType.pending),
                      ),

                    const SizedBox(height: 20),

                    // ─── Section 2: Active Students ───
                    _sectionHeader(
                      '✅ Active Students',
                      active.length,
                      AppTheme.accent,
                    ),
                    if (active.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No active students',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    else
                      ...active.map(
                        (s) => _studentCard(s, _StudentCardType.active),
                      ),

                    const SizedBox(height: 20),

                    // ─── Section 3: Removed Students ───
                    _sectionHeader(
                      '🚫 Removed Students',
                      removed.length,
                      AppTheme.error,
                    ),
                    if (removed.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No removed students',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    else
                      ...removed.map(
                        (s) => _studentCard(s, _StudentCardType.removed),
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  // ─── Class-wise Dashboard ───
  Widget _buildClassWiseDashboard(
    List<UserModel> pending,
    List<UserModel> active,
    List<UserModel> removed,
  ) {
    // Collect all unique class names
    final allStudents = [...pending, ...active, ...removed];
    final classNames = <String>{};
    for (final s in allStudents) {
      classNames.add(
        s.className?.isNotEmpty == true ? s.className! : 'Unassigned',
      );
    }

    if (classNames.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedClasses = classNames.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '📊 Class-wise Overview',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        ...sortedClasses.map((className) {
          final classPending = pending
              .where(
                (s) =>
                    (s.className?.isNotEmpty == true
                        ? s.className!
                        : 'Unassigned') ==
                    className,
              )
              .length;
          final classActive = active
              .where(
                (s) =>
                    (s.className?.isNotEmpty == true
                        ? s.className!
                        : 'Unassigned') ==
                    className,
              )
              .length;
          final classRemoved = removed
              .where(
                (s) =>
                    (s.className?.isNotEmpty == true
                        ? s.className!
                        : 'Unassigned') ==
                    className,
              )
              .length;
          final total = classPending + classActive + classRemoved;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(
              children: [
                // Class icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.school,
                      size: 18,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Class name + total
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        className,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '$total student${total == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status chips
                if (classPending > 0) _classChip('$classPending', Colors.amber),
                if (classActive > 0)
                  _classChip('$classActive', AppTheme.accent),
                if (classRemoved > 0)
                  _classChip('$classRemoved', AppTheme.error),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _classChip(String count, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        count,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _statPill(String count, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _studentCard(UserModel student, _StudentCardType type) {
    final Color accentColor = switch (type) {
      _StudentCardType.pending => Colors.amber,
      _StudentCardType.active => AppTheme.accent,
      _StudentCardType.removed => AppTheme.error,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: accentColor.withValues(alpha: 0.15),
              child: Text(
                student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (student.rollNumber != null &&
                      student.rollNumber!.isNotEmpty)
                    Text(
                      'Roll: ${student.rollNumber}  •  Class: ${student.className ?? '—'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  Text(
                    student.email,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Action buttons based on type
            if (type == _StudentCardType.pending) ...[
              IconButton(
                icon: const Icon(Icons.check_circle, color: AppTheme.accent),
                tooltip: 'Approve',
                onPressed: () async {
                  await FirestoreService().approveStudent(student.uid);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${student.name} approved ✓'),
                        backgroundColor: AppTheme.accent,
                      ),
                    );
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.cancel, color: AppTheme.error),
                tooltip: 'Reject',
                onPressed: () async {
                  await FirestoreService().removeStudent(student.uid);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${student.name} rejected'),
                        backgroundColor: AppTheme.error,
                      ),
                    );
                  }
                },
              ),
            ] else if (type == _StudentCardType.active)
              IconButton(
                icon: const Icon(
                  Icons.person_remove,
                  color: AppTheme.error,
                  size: 20,
                ),
                tooltip: 'Remove Student',
                onPressed: () => _confirmDelete(
                  context,
                  'Remove Student',
                  'Remove "${student.name}" from the class? They will not be able to access the app.',
                  () => FirestoreService().removeStudent(student.uid),
                ),
              )
            else if (type == _StudentCardType.removed)
              IconButton(
                icon: const Icon(
                  Icons.restore,
                  color: AppTheme.accent,
                  size: 20,
                ),
                tooltip: 'Reinstate Student',
                onPressed: () async {
                  await FirestoreService().reinstateStudent(student.uid);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${student.name} reinstated ✓'),
                        backgroundColor: AppTheme.accent,
                      ),
                    );
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  // ─── Tab 3: Tasks ───
  Widget _buildTasksTab(UserModel? user) {
    return StreamBuilder<List<TaskModel>>(
      stream: FirestoreService().getAllTasks(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = snapshot.data ?? [];

        if (tasks.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.task_outlined,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 16),
                Text(
                  'No tasks created yet',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap + to create your first task',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            final isOverdue = task.isOverdue;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                (isOverdue ? AppTheme.error : AppTheme.primary)
                                    .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            isOverdue ? Icons.warning_amber : Icons.task_alt,
                            color: isOverdue
                                ? AppTheme.error
                                : AppTheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                '${task.subject} • Due: ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isOverdue
                                      ? AppTheme.error
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppTheme.error,
                            size: 20,
                          ),
                          onPressed: () => _confirmDelete(
                            context,
                            'Delete Task',
                            'Are you sure you want to delete "${task.title}"?',
                            () => FirestoreService().deleteTask(task.id),
                          ),
                        ),
                      ],
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        task.description,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ─── Tab 4: Notes ───
  Widget _buildNotesTab(UserModel? user) {
    return StreamBuilder<List<NoteModel>>(
      stream: FirestoreService().getAllNotes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final notes = snapshot.data ?? [];

        if (notes.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.note_outlined,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 16),
                Text(
                  'No notes uploaded yet',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap + to upload your first note',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notes.length,
          itemBuilder: (context, index) {
            final note = notes[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf,
                    color: AppTheme.accent,
                    size: 22,
                  ),
                ),
                title: Text(
                  note.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '${note.subject} • ${note.date.day}/${note.date.month}/${note.date.year}',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.open_in_new,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      onPressed: () async {
                        final uri = Uri.parse(note.pdfUrl);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppTheme.error,
                        size: 20,
                      ),
                      onPressed: () => _confirmDelete(
                        context,
                        'Delete Note',
                        'Are you sure you want to delete "${note.title}"?',
                        () => FirestoreService().deleteNote(note.id),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ─── Tab 5: Exams ───
  Widget _buildExamsTab(UserModel? user) {
    return StreamBuilder<List<ExamModel>>(
      stream: FirestoreService().getAllExams(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final exams = snapshot.data ?? [];

        if (exams.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 16),
                Text(
                  'No exams created yet',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap + to create your first exam',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          itemCount: exams.length,
          itemBuilder: (context, index) {
            final exam = exams[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _examStatusColor(
                      exam.status,
                    ).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.quiz, color: _examStatusColor(exam.status)),
                ),
                title: Text(
                  exam.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${exam.subject} • ${exam.questions.length} Qs • ${exam.duration} min',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildStatusChip(exam.status),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppTheme.error,
                        size: 20,
                      ),
                      onPressed: () => _confirmDelete(
                        context,
                        'Delete Exam',
                        'Are you sure you want to delete "${exam.title}"? All student sessions will also be deleted.',
                        () => FirestoreService().deleteExam(exam.id),
                      ),
                    ),
                  ],
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ExamDashboardScreen(exam: exam),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Color _examStatusColor(String status) {
    switch (status) {
      case 'live':
        return AppTheme.accent;
      case 'ended':
        return AppTheme.error;
      default:
        return AppTheme.textSecondary;
    }
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _examStatusColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: _examStatusColor(status),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ─── Confirmation Dialog ───
  void _confirmDelete(
    BuildContext context,
    String title,
    String message,
    Future<dynamic> Function() onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () async {
              Navigator.pop(ctx);
              await onConfirm();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Deleted successfully'),
                    backgroundColor: AppTheme.accent,
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

/// Student card types for the teacher's student management panel
enum _StudentCardType { pending, active, removed }
