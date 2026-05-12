import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

/// Provider for authentication state and user management.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<User?>? _authSubscription;

  // ── User management state (admin only) ──
  List<UserModel> _allUsers = [];
  List<UserModel> _pendingUsers = [];
  bool _usersLoading = false;
  StreamSubscription<QuerySnapshot>? _usersSubscription;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isApproved => _currentUser?.isApproved ?? false;
  String? get errorMessage => _errorMessage;

  List<UserModel> get allUsers => _allUsers;
  List<UserModel> get pendingUsers => _pendingUsers;
  List<UserModel> get approvedStaff =>
      _allUsers.where((u) => u.isApproved && u.isStaff).toList();
  bool get usersLoading => _usersLoading;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authSubscription = _authService.authStateChanges.listen((user) async {
      if (user != null) {
        await _loadUserData(user.uid);
      } else {
        _currentUser = null;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      final doc = await _firestoreService.getDocument(
        AppConstants.usersCollection,
        uid,
      );
      if (doc.exists && doc.data() != null) {
        _currentUser = UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      // User document may not exist yet
    }
  }

  /// Sign in with email and password.
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.signInWithEmail(email, password);
      if (credential.user != null) {
        // Load user data first to check approval
        await _loadUserData(credential.user!.uid);

        // Check if user is approved (admins are always approved)
        if (_currentUser != null && !_currentUser!.isApproved && !_currentUser!.isAdmin) {
          _errorMessage = 'Your account is pending approval. Please wait for an admin to approve your registration.';
          await _authService.signOut();
          _currentUser = null;
          _isLoading = false;
          notifyListeners();
          return false;
        }

        // Update last login
        await _firestoreService.setDocument(
          AppConstants.usersCollection,
          credential.user!.uid,
          {'lastLogin': DateTime.now()},
        );
        await _loadUserData(credential.user!.uid);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register a new staff account (pending approval).
  Future<bool> register(
      String email, String password, String displayName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.registerWithEmail(email, password);
      if (credential.user != null) {
        await _authService.updateDisplayName(displayName);

        final user = UserModel(
          uid: credential.user!.uid,
          email: email.trim(),
          displayName: displayName.trim(),
          role: 'staff',
          isApproved: false, // Requires admin approval
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
        );

        await _firestoreService.setDocument(
          AppConstants.usersCollection,
          credential.user!.uid,
          user.toMap(),
          merge: false,
        );

        // Sign out immediately — they must wait for approval
        await _authService.signOut();
        _currentUser = null;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ──────────────────────────────────────────────────────
  //  Admin: User Management
  // ──────────────────────────────────────────────────────

  /// Initialize the real-time stream of all users (admin only).
  void initUsersStream() {
    if (!isAdmin) return;
    _usersSubscription?.cancel();
    _usersLoading = true;
    notifyListeners();

    _usersSubscription = _firestoreService
        .getStream(AppConstants.usersCollection, orderBy: 'createdAt')
        .listen((snapshot) {
      _allUsers = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
      _pendingUsers = _allUsers.where((u) => !u.isApproved && u.isStaff).toList();
      _usersLoading = false;
      notifyListeners();
    });
  }

  /// Approve a pending staff registration.
  Future<bool> approveUser(String uid) async {
    if (!isAdmin) return false;
    try {
      await _firestoreService.updateDocument(
        AppConstants.usersCollection,
        uid,
        {'isApproved': true},
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to approve user.';
      notifyListeners();
      return false;
    }
  }

  /// Reject/deny a pending staff registration.
  Future<bool> rejectUser(String uid) async {
    if (!isAdmin) return false;
    try {
      await _firestoreService.deleteDocument(
        AppConstants.usersCollection,
        uid,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to reject user.';
      notifyListeners();
      return false;
    }
  }

  /// Delete a staff account (admin only). Removes the Firestore user document.
  /// Note: The Firebase Auth account must be removed via Firebase Console or
  /// Cloud Functions, as client SDK cannot delete other users' auth accounts.
  Future<bool> deleteUser(String uid) async {
    if (!isAdmin) return false;
    // Prevent admin from deleting themselves
    if (uid == _currentUser?.uid) {
      _errorMessage = 'You cannot delete your own account.';
      notifyListeners();
      return false;
    }
    try {
      await _firestoreService.deleteDocument(
        AppConstants.usersCollection,
        uid,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete user.';
      notifyListeners();
      return false;
    }
  }

  /// Change a user's role (admin can promote staff to admin or demote).
  Future<bool> changeUserRole(String uid, String newRole) async {
    if (!isAdmin) return false;
    try {
      await _firestoreService.updateDocument(
        AppConstants.usersCollection,
        uid,
        {'role': newRole},
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to change role.';
      notifyListeners();
      return false;
    }
  }

  /// Admin updates a user's profile info (display name, email).
  Future<bool> updateUserInfo(String uid, {String? displayName, String? email}) async {
    if (!isAdmin) return false;
    try {
      final data = <String, dynamic>{};
      if (displayName != null && displayName.trim().isNotEmpty) {
        data['displayName'] = displayName.trim();
      }
      if (email != null && email.trim().isNotEmpty) {
        data['email'] = email.trim();
      }
      if (data.isEmpty) return false;
      await _firestoreService.updateDocument(
        AppConstants.usersCollection,
        uid,
        data,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update user info.';
      notifyListeners();
      return false;
    }
  }

  /// Admin creates a new staff account directly (pre-approved).
  Future<bool> createStaffAccount(
      String email, String password, String displayName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Save current admin credentials
      final adminUser = _authService.currentUser;

      final credential = await _authService.registerWithEmail(email, password);
      if (credential.user != null) {
        await _authService.updateDisplayName(displayName);

        final user = UserModel(
          uid: credential.user!.uid,
          email: email.trim(),
          displayName: displayName.trim(),
          role: 'staff',
          isApproved: true, // Pre-approved by admin
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
        );

        await _firestoreService.setDocument(
          AppConstants.usersCollection,
          credential.user!.uid,
          user.toMap(),
          merge: false,
        );

        // Sign out the newly created account
        await _authService.signOut();

        // Re-sign in the admin (Firebase switches auth to new account on create)
        if (adminUser != null) {
          // We need admin to re-authenticate. The caller should handle this.
        }
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign out.
  Future<void> signOut() async {
    _usersSubscription?.cancel();
    await _authService.signOut();
    _currentUser = null;
    _allUsers = [];
    _pendingUsers = [];
    notifyListeners();
  }

  /// Send password reset email.
  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.resetPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update display name.
  Future<bool> updateDisplayName(String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.updateDisplayName(name);
      await _firestoreService.updateDocument(
        AppConstants.usersCollection,
        _currentUser!.uid,
        {'displayName': name.trim()},
      );
      _currentUser = _currentUser!.copyWith(displayName: name.trim());
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update name.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update profile photo (base64 encoded).
  Future<bool> updateProfilePhoto(String base64Image) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.updateDocument(
        AppConstants.usersCollection,
        _currentUser!.uid,
        {'photoBase64': base64Image},
      );
      _currentUser = _currentUser!.copyWith(photoBase64: base64Image);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update profile photo.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Remove profile photo.
  Future<bool> removeProfilePhoto() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.updateDocument(
        AppConstants.usersCollection,
        _currentUser!.uid,
        {'photoBase64': ''},
      );
      _currentUser = _currentUser!.copyWith(photoBase64: '');
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to remove profile photo.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _usersSubscription?.cancel();
    super.dispose();
  }
}
