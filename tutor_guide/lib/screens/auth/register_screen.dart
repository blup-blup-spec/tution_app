import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Teacher fields
  final _teacherFormKey = GlobalKey<FormState>();
  final _teacherEmailController = TextEditingController();
  final _teacherPasswordController = TextEditingController();
  final _teacherSecretKeyController = TextEditingController();
  bool _teacherObscurePassword = true;

  // Student fields
  final _studentFormKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController();
  final _studentRollController = TextEditingController();
  final _studentClassController = TextEditingController();
  final _studentEmailController = TextEditingController();
  final _studentPasswordController = TextEditingController();
  bool _studentObscurePassword = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _teacherEmailController.dispose();
    _teacherPasswordController.dispose();
    _teacherSecretKeyController.dispose();
    _studentNameController.dispose();
    _studentRollController.dispose();
    _studentClassController.dispose();
    _studentEmailController.dispose();
    _studentPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleTeacherRegister() async {
    if (!_teacherFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.registerTeacher(
      email: _teacherEmailController.text,
      password: _teacherPasswordController.text,
      secretKey: _teacherSecretKeyController.text,
    );
    if (success && mounted) {
      // Teacher goes directly into the app (AuthWrapper handles routing)
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleStudentRegister() async {
    if (!_studentFormKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.registerStudent(
      name: _studentNameController.text,
      rollNumber: _studentRollController.text,
      className: _studentClassController.text,
      email: _studentEmailController.text,
      password: _studentPasswordController.text,
    );
    if (success && mounted) {
      // Student is signed out — show success message and go back to login
      _showStudentRegisteredDialog();
    }
  }

  void _showStudentRegisteredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.accent, size: 28),
            SizedBox(width: 10),
            Text('Registered!'),
          ],
        ),
        content: const Text(
          'Your account has been created.\n\n'
          'Please wait for admin approval before you can login.\n'
          'Contact your teacher for approval.',
          style: TextStyle(color: AppTheme.textSecondary, height: 1.5),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context); // Back to login
            },
            child: const Text('Go to Login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Register',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              tabs: const [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.school, size: 18),
                      SizedBox(width: 6),
                      Text('Teacher'),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person, size: 18),
                      SizedBox(width: 6),
                      Text('Student'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildTeacherForm(), _buildStudentForm()],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Teacher Registration Form ───
  Widget _buildTeacherForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _teacherFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            // Info box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.accent, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You need a secret key from the administrator to register as a teacher.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _buildLabel('Secret Key'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _teacherSecretKeyController,
              obscureText: true,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Enter the secret key',
                prefixIcon: Icon(
                  Icons.vpn_key_outlined,
                  color: AppTheme.textSecondary,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'Secret key is required';
                return null;
              },
            ),
            const SizedBox(height: 20),

            _buildLabel('Email Address'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _teacherEmailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'teacher@example.com',
                prefixIcon: Icon(
                  Icons.mail_outline,
                  color: AppTheme.textSecondary,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter your email';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 20),

            _buildLabel('Password'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _teacherPasswordController,
              obscureText: _teacherObscurePassword,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Min 6 characters',
                prefixIcon: const Icon(
                  Icons.lock_outline,
                  color: AppTheme.textSecondary,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _teacherObscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () => setState(
                    () => _teacherObscurePassword = !_teacherObscurePassword,
                  ),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter a password';
                if (v.length < 6) return 'At least 6 characters';
                return null;
              },
            ),
            const SizedBox(height: 28),

            // Error
            _buildError(),

            // Register button
            Consumer<AuthProvider>(
              builder: (_, auth, __) {
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _handleTeacherRegister,
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Register as Teacher'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ─── Student Registration Form ───
  Widget _buildStudentForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _studentFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Approval notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'After registration, your account needs admin approval before you can access the app.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildLabel('Full Name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _studentNameController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Enter your full name',
                prefixIcon: Icon(
                  Icons.person_outline,
                  color: AppTheme.textSecondary,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter your name';
                return null;
              },
            ),
            const SizedBox(height: 20),

            _buildLabel('Roll Number'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _studentRollController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'e.g. 2024CS001',
                prefixIcon: Icon(
                  Icons.badge_outlined,
                  color: AppTheme.textSecondary,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'Enter your roll number';
                return null;
              },
            ),
            const SizedBox(height: 20),

            _buildLabel('Class'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _studentClassController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'e.g. CSE 3rd Year',
                prefixIcon: Icon(
                  Icons.class_outlined,
                  color: AppTheme.textSecondary,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter your class';
                return null;
              },
            ),
            const SizedBox(height: 20),

            _buildLabel('Email Address'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _studentEmailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'student@example.com',
                prefixIcon: Icon(
                  Icons.mail_outline,
                  color: AppTheme.textSecondary,
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter your email';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 20),

            _buildLabel('Password'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _studentPasswordController,
              obscureText: _studentObscurePassword,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Min 6 characters',
                prefixIcon: const Icon(
                  Icons.lock_outline,
                  color: AppTheme.textSecondary,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _studentObscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () => setState(
                    () => _studentObscurePassword = !_studentObscurePassword,
                  ),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter a password';
                if (v.length < 6) return 'At least 6 characters';
                return null;
              },
            ),
            const SizedBox(height: 28),

            // Error
            _buildError(),

            // Register button
            Consumer<AuthProvider>(
              builder: (_, auth, __) {
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _handleStudentRegister,
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Register as Student'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ───
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.textPrimary,
      ),
    );
  }

  Widget _buildError() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        if (auth.error != null) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppTheme.error,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      auth.error!,
                      style: const TextStyle(
                        color: AppTheme.error,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
