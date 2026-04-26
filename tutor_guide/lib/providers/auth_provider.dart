import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _userModel != null;
  bool get isPendingApproval => _userModel?.isPendingApproval ?? false;
  User? get firebaseUser => _authService.currentUser;

  /// Initialize — check if user is already signed in
  Future<void> init() async {
    final user = _authService.currentUser;
    if (user != null) {
      await _loadUserModel(user.uid);
    }
  }

  /// Sign in and load role
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      final credential = await _authService.signIn(email, password);
      await _loadUserModel(credential.user!.uid);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapAuthError(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _authService.signOut();
    _userModel = null;
    _error = null;
    notifyListeners();
  }

  /// Register a teacher (requires secret key) — stays signed in
  Future<bool> registerTeacher({
    required String email,
    required String password,
    required String secretKey,
  }) async {
    _setLoading(true);
    _error = null;

    // Validate secret key
    if (secretKey.trim() != 'TEACH2024') {
      _error = 'Invalid secret key. Contact your administrator.';
      _setLoading(false);
      return false;
    }

    try {
      final credential = await _authService.register(email, password);
      final user = UserModel(
        uid: credential.user!.uid,
        name: email.split('@').first,
        email: email.trim(),
        role: 'teacher',
        approved: true, // teachers are auto-approved
      );
      await _firestoreService.createUser(user);
      await _loadUserModel(credential.user!.uid);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapAuthError(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Register a student — signs out after creating account
  /// Student must login manually after registration
  /// Student also needs admin approval before accessing the app
  Future<bool> registerStudent({
    required String name,
    required String rollNumber,
    required String className,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      final credential = await _authService.register(email, password);
      final user = UserModel(
        uid: credential.user!.uid,
        name: name.trim(),
        email: email.trim(),
        role: 'student',
        rollNumber: rollNumber.trim(),
        className: className.trim(),
        approved: false, // requires admin approval
      );
      await _firestoreService.createUser(user);
      // Sign out — student must login manually after registration
      await _authService.signOut();
      _userModel = null;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapAuthError(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  /// Refresh user data (to check if approval status changed)
  Future<void> refreshUser() async {
    final user = _authService.currentUser;
    if (user != null) {
      await _loadUserModel(user.uid);
    }
  }

  /// Load user model from Firestore
  Future<void> _loadUserModel(String uid) async {
    _userModel = await _firestoreService.getUser(uid);
    notifyListeners();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return 'Authentication error: $code';
    }
  }
}
